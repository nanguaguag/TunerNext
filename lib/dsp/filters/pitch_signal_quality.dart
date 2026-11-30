import 'dart:math' as math;
import 'dart:typed_data';

import '../../domain/models/dsp_enums.dart';
import '../fft/fft.dart';
import '../fft/frequency_spectrum.dart';
import '../pitch/polynomial_fit.dart';
import '../windowing/windowing.dart';
import 'acoustic_weighting.dart';

/// Unweighted signal evidence, independent of the pitch engine's confidence.
/// Buffers are reused and owned by the analysis pipeline.
class PitchSignalQuality {
  PitchSignalQuality(int frameSize)
    : samples = Float32List(frameSize),
      _windowed = Float32List(frameSize),
      _spectrum = Float32List(frameSize + 2),
      _fft = FFT(frameSize),
      _window = Windowing.getWindow(WindowingFunction.hanning, frameSize);

  /// Exactly one analysis frame, with its DC mean removed.
  final Float32List samples;
  final Float32List _windowed;
  final Float32List _spectrum;
  final FFT _fft;
  final Float32List _window;

  Float32List? _weightedSamples;
  Float32List? _weightedSpectrum;
  Float32List? _weightAmps;
  AcousticWeightingMode? _cachedWeightMode;
  int? _cachedWeightSampleRate;
  bool _weightedCacheReady = false;

  /// AC RMS in normalized PCM units, excluding constant microphone bias.
  double rms = 0;

  /// Copies a finite PCM frame, removes its mean, and computes its AC energy.
  /// Returns false for NaN/Inf input; caller must discard the whole frame.
  bool prepare(Float32List input) {
    rms = 0;
    _weightedCacheReady = false;
    var sum = 0.0;
    for (var i = 0; i < samples.length; i++) {
      if (!input[i].isFinite) return false;
      sum += input[i];
    }
    final mean = sum / samples.length;
    var sumSquares = 0.0;
    for (var i = 0; i < samples.length; i++) {
      final value = input[i] - mean;
      samples[i] = value;
      sumSquares += value * value;
    }
    rms = math.sqrt(sumSquares / samples.length);
    return rms.isFinite;
  }

  /// Geometric / arithmetic mean of Hann-windowed power, excluding DC/Nyquist.
  /// White Gaussian noise approaches exp(-EulerGamma) ≈ 0.56, not 1, for a
  /// single-frame periodogram. Tonal spectra approach zero. This is not SNR.
  double spectralFlatness() {
    for (var i = 0; i < samples.length; i++) {
      _windowed[i] = samples[i] * _window[i];
    }
    _fft.fftReal(_windowed, _spectrum);
    final end = samples.length ~/ 2;
    var sumPower = 0.0;
    for (var bin = 1; bin < end; bin++) {
      final re = _spectrum[2 * bin];
      final im = _spectrum[2 * bin + 1];
      sumPower += re * re + im * im;
    }
    if (!sumPower.isFinite || sumPower <= 0 || end <= 1) return 1;
    final meanPower = sumPower / (end - 1);
    // Relative numerical floor keeps the statistic invariant to signal gain.
    final floor = meanPower * 1e-12;
    var sumLogPower = 0.0;
    for (var bin = 1; bin < end; bin++) {
      final re = _spectrum[2 * bin];
      final im = _spectrum[2 * bin + 1];
      sumLogPower += math.log(math.max(re * re + im * im, floor));
    }
    return (math.exp(sumLogPower / (end - 1)) / meanPower).clamp(0.0, 1.0);
  }

  /// Copies the last computed Hann complex & squared-amplitude spectrum into [target].
  /// Assumes [spectralFlatness] has already been called for the current prepared frame.
  void copyLastHannSpectrumTo(FrequencySpectrum target) {
    final len = math.min(target.spectrum.length, _spectrum.length);
    for (var i = 0; i < len; i++) {
      target.spectrum[i] = _spectrum[i];
    }
    target.computeAmplitudeSpectrumSquared();
  }

  /// Exact overlap-energy NSDF near the proposed period, in O(N).
  /// Rejects periods longer than half a frame: at least two cycles are needed.
  /// A local three-lag interpolation avoids a high-frequency integer-lag gate.
  double periodicity(double periodSamples) {
    if (!periodSamples.isFinite ||
        periodSamples < 2 ||
        periodSamples > samples.length / 2) {
      return 0;
    }
    return _interpolatedNsdf(samples, periodSamples);
  }

  /// Extended overlap-energy NSDF allowing low-frequency periods up to 80% of
  /// the frame (with >= 256 overlap samples), enabling Bass E1 / B0 / Piano A0
  /// verification at 2048-sample frames.
  double lowFrequencyPeriodicity(double periodSamples) {
    if (!periodSamples.isFinite || periodSamples < 2) {
      return 0;
    }
    final maxAllowed = math.min(samples.length * 0.80, samples.length - 256.0);
    if (maxAllowed < 2 || periodSamples > maxAllowed) {
      return 0;
    }
    return _interpolatedNsdf(samples, periodSamples);
  }

  /// Computes periodicity after applying frequency-domain [weighting] to the
  /// prepared DC-removed signal, rescuing weighted pitches in low-frequency hum.
  double weightedPeriodicity(
    double periodSamples,
    AcousticWeighting weighting,
    int sampleRate, {
    bool allowLowFrequency = false,
  }) {
    if (weighting.mode == AcousticWeightingMode.none) {
      return allowLowFrequency
          ? lowFrequencyPeriodicity(periodSamples)
          : periodicity(periodSamples);
    }
    if (!periodSamples.isFinite || periodSamples < 2) {
      return 0;
    }
    final maxAllowed = allowLowFrequency
        ? math.min(samples.length * 0.80, samples.length - 256.0)
        : samples.length / 2.0;
    if (maxAllowed < 2 || periodSamples > maxAllowed) {
      return 0;
    }

    _ensureWeightedSamples(weighting, sampleRate);
    return _interpolatedNsdf(_weightedSamples!, periodSamples);
  }

  void _ensureWeightedSamples(AcousticWeighting weighting, int sampleRate) {
    final n = samples.length;
    final half = n ~/ 2;
    _weightedSamples ??= Float32List(n);
    _weightedSpectrum ??= Float32List(n + 2);
    if (_weightAmps == null ||
        _cachedWeightMode != weighting.mode ||
        _cachedWeightSampleRate != sampleRate) {
      final amps = Float32List(half + 1);
      final df = sampleRate / n;
      for (var bin = 1; bin < half; bin++) {
        amps[bin] = weighting.applyToAmplitude(1.0, bin * df);
      }
      _weightAmps = amps;
      _cachedWeightMode = weighting.mode;
      _cachedWeightSampleRate = sampleRate;
      _weightedCacheReady = false;
    }
    if (_weightedCacheReady) return;

    _fft.fftReal(samples, _weightedSpectrum!);
    _weightedSpectrum![0] = 0.0;
    _weightedSpectrum![1] = 0.0;
    _weightedSpectrum![n] = 0.0;
    _weightedSpectrum![n + 1] = 0.0;
    final amps = _weightAmps!;
    for (var bin = 1; bin < half; bin++) {
      final w = amps[bin];
      _weightedSpectrum![2 * bin] *= w;
      _weightedSpectrum![2 * bin + 1] *= w;
    }
    _fft.ifftReal(_weightedSpectrum!, _weightedSamples!);
    _weightedCacheReady = true;
  }

  double _interpolatedNsdf(Float32List buffer, double periodSamples) {
    final lag = periodSamples.round().clamp(1, buffer.length - 2);
    final left = _nsdfOn(buffer, lag - 1);
    final center = _nsdfOn(buffer, lag);
    final right = _nsdfOn(buffer, lag + 1);
    if (center >= left && center >= right) {
      return getPeakOfPolynomialFit(
        left,
        center,
        right,
        lag.toDouble(),
        1,
      ).value.clamp(0.0, 1.0);
    }
    return math.max(center, math.max(left, right)).clamp(0.0, 1.0);
  }

  double _nsdfOn(Float32List buffer, int lag) {
    if (lag < 0 || lag >= buffer.length) return 0;
    var cross = 0.0;
    var energy = 0.0;
    for (var i = 0; i + lag < buffer.length; i++) {
      final a = buffer[i];
      final b = buffer[i + lag];
      cross += a * b;
      energy += a * a + b * b;
    }
    return energy > 0 ? (2 * cross / energy).clamp(-1.0, 1.0) : 0;
  }
}
