import 'dart:math' as math;
import 'dart:typed_data';

import '../../domain/models/dsp_enums.dart';
import '../fft/fft.dart';
import '../pitch/polynomial_fit.dart';
import '../windowing/windowing.dart';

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

  /// AC RMS in normalized PCM units, excluding constant microphone bias.
  double rms = 0;

  /// Copies a finite PCM frame, removes its mean, and computes its AC energy.
  /// Returns false for NaN/Inf input; caller must discard the whole frame.
  bool prepare(Float32List input) {
    rms = 0;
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

  /// Exact overlap-energy NSDF near the proposed period, in O(N).
  /// Rejects periods longer than half a frame: at least two cycles are needed.
  /// A local three-lag interpolation avoids a high-frequency integer-lag gate.
  double periodicity(double periodSamples) {
    if (!periodSamples.isFinite ||
        periodSamples < 2 ||
        periodSamples > samples.length / 2) {
      return 0;
    }
    final lag = periodSamples.round();
    final left = _nsdf(lag - 1);
    final center = _nsdf(lag);
    final right = _nsdf(lag + 1);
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

  double _nsdf(int lag) {
    var cross = 0.0;
    var energy = 0.0;
    for (var i = 0; i + lag < samples.length; i++) {
      final a = samples[i];
      final b = samples[i + lag];
      cross += a * b;
      energy += a * a + b * b;
    }
    return energy > 0 ? (2 * cross / energy).clamp(-1.0, 1.0) : 0;
  }
}
