import 'dart:math' as math;
import 'dart:typed_data';
import '../../domain/models/dsp_enums.dart';
import '../correlation/auto_correlation.dart';
import '../correlation/correlation.dart';
import '../filters/acoustic_weighting.dart';
import 'pitch_detector_interface.dart';
import 'polynomial_fit.dart';

/// McLeod Pitch Method (MPM) pitch detection engine.
///
/// References:
/// Philip McLeod and Geoff Wyvill, "A Smarter Way to Find Pitch", ICMC 2005.
///
/// MPM evaluates the Normalized Square Difference Function (NSDF) and selects
/// the first peak exceeding a ratio [peakThresholdRatio] of the global maximum
/// after the initial positive lobe. Harmonic ambiguity still requires validation.
class McLeodPitchDetector implements PitchDetector {
  /// Creates an instance of [McLeodPitchDetector].
  ///
  /// - [cutoffClarity]: Minimum NSDF peak height (clarity) required to consider
  ///   the signal voiced (default 0.45).
  /// - [peakThresholdRatio]: Fractional multiplier $k$ applied to the global
  ///   maximum peak to select the first peak (default 0.85).
  McLeodPitchDetector({
    this.cutoffClarity = 0.45,
    this.peakThresholdRatio = 0.85,
  });

  /// Minimum periodicity clarity required to declare a voiced pitch.
  final double cutoffClarity;

  /// Threshold factor $k$ applied to the global maximum NSDF peak.
  final double peakThresholdRatio;

  Correlation? _correlator;
  Float32List? _dcRemovedBuffer;
  Float32List? _autoCorrValues;
  Float32List? _nsdfBuffer;

  /// Calculates the Normalized Square Difference Function (NSDF) directly from time-domain samples.
  ///
  /// Formula:
  /// $$n[\tau] = \frac{2 \sum_{j=0}^{W-1} x[j] x[j+\tau]}{\sum_{j=0}^{W-1} x[j]^2 + \sum_{j=0}^{W-1} x[j+\tau]^2}$$
  static void computeNsdfDirect(
    Float32List samples,
    Float32List nsdfOut, {
    int? maxLag,
  }) {
    final effectiveMaxLag =
        maxLag ?? math.min(samples.length ~/ 2, nsdfOut.length);
    final windowSize = samples.length - effectiveMaxLag;
    if (windowSize <= 0) return;

    var energy0 = 0.0;
    for (var j = 0; j < windowSize; j++) {
      final v = samples[j];
      energy0 += v * v;
    }

    var energyTau = energy0;
    nsdfOut[0] = 1.0;

    for (var tau = 1; tau < effectiveMaxLag; tau++) {
      final oldVal = samples[tau - 1];
      final newVal = samples[tau + windowSize - 1];
      energyTau = math.max(0.0, energyTau - oldVal * oldVal + newVal * newVal);

      var crossCorr = 0.0;
      for (var j = 0; j < windowSize; j++) {
        crossCorr += samples[j] * samples[j + tau];
      }

      final denom = energy0 + energyTau;
      nsdfOut[tau] = denom > 1e-9
          ? (2.0 * crossCorr / denom).clamp(-1.0, 1.0)
          : 0.0;
    }
  }

  /// Calculates the NSDF approximation from zero-padded autocorrelation values.
  ///
  /// For quasi-stationary frames:
  /// $$\sum x[j]^2 + \sum x[j+\tau]^2 \approx 2 R_{xx}[0] \cdot \frac{N - \tau}{N}$$
  static void computeNsdfFromCorrelation(
    AutoCorrelationData autoCorrelation,
    Float32List nsdfOut,
  ) {
    final r0 = autoCorrelation.values[0];
    if (r0 <= 1e-9 || r0.isNaN) {
      nsdfOut.fillRange(0, nsdfOut.length, 0.0);
      return;
    }

    final n = autoCorrelation.size;
    final limit = math.min(n ~/ 2, nsdfOut.length);
    nsdfOut[0] = 1.0;

    for (var tau = 1; tau < limit; tau++) {
      final taper = (n - tau) / n;
      final denom = 2.0 * r0 * taper;
      nsdfOut[tau] = denom > 1e-9
          ? (2.0 * autoCorrelation.values[tau] / denom).clamp(-1.0, 1.0)
          : 0.0;
    }
  }

  @override
  PitchDetectionResult detectPitch({
    required Float32List samples,
    required int sampleRate,
    double frequencyMin = 16.0,
    double frequencyMax = 20000.0,
    AcousticWeighting? weighting,
  }) {
    final size = samples.length;
    if (size < 64 || sampleRate <= 0) return PitchDetectionResult.silence;

    final extendedLimit = (size * 3) ~/ 4;
    if (_correlator == null ||
        _correlator!.size != size ||
        _dcRemovedBuffer?.length != size) {
      _correlator = Correlation(size);
      _dcRemovedBuffer = Float32List(size);
      _autoCorrValues = Float32List(size);
      _nsdfBuffer = Float32List(extendedLimit);
    }

    // 1. DC removal & RMS silence gate (ACOUSTIC-01 Layer 1)
    var sum = 0.0;
    for (var i = 0; i < size; i++) {
      sum += samples[i];
    }
    final mean = sum / size;
    var sumSq = 0.0;
    for (var i = 0; i < size; i++) {
      final s = samples[i] - mean;
      _dcRemovedBuffer![i] = s;
      sumSq += s * s;
    }
    final rms = math.sqrt(sumSq / size);
    if (rms < 1e-4) return PitchDetectionResult.silence;

    // 2. Fast autocorrelation via FFT with optional acoustic weighting
    _correlator!.correlate(
      _dcRemovedBuffer!,
      _autoCorrValues!,
      weighting: weighting,
      sampleRate: sampleRate,
    );

    final r0 = _autoCorrValues![0];
    if (r0 <= 1e-9 || r0.isNaN) return PitchDetectionResult.silence;

    // 3. Compute NSDF sequence
    final isWeighted =
        weighting != null && weighting.mode != AcousticWeightingMode.none;
    final limit = isWeighted ? size ~/ 2 : extendedLimit;
    if (!isWeighted) {
      // Exact McLeod & Wyvill (2005) overlap-energy recurrence using FFT Rxx[tau].
      // Correlation Rxx is scaled relative to sumSq by 2 * size (acScale = r0 / sumSq).
      final acScale = sumSq > 1e-12 ? r0 / sumSq : 1.0;
      var m = 2.0 * r0;
      _nsdfBuffer![0] = 1.0;
      for (var tau = 1; tau < limit; tau++) {
        final a = _dcRemovedBuffer![tau - 1];
        final b = _dcRemovedBuffer![size - tau];
        m = math.max(0.0, m - (a * a + b * b) * acScale);
        _nsdfBuffer![tau] = m > 1e-9
            ? (2.0 * _autoCorrValues![tau] / m).clamp(-1.0, 1.0)
            : 0.0;
      }
    } else {
      _nsdfBuffer![0] = 1.0;
      for (var tau = 1; tau < limit; tau++) {
        final taper = (size - tau) / size;
        final denom = 2.0 * r0 * taper;
        _nsdfBuffer![tau] = denom > 1e-9
            ? (2.0 * _autoCorrValues![tau] / denom).clamp(-1.0, 1.0)
            : 0.0;
      }
    }

    // 4. Calculate search range for candidate lags
    final minLag = (frequencyMax > 0.0)
        ? (sampleRate / frequencyMax).floor().clamp(1, limit - 2)
        : 1;
    final maxLag = (frequencyMin > 0.0)
        ? (sampleRate / frequencyMin).ceil().clamp(minLag + 1, limit - 1)
        : limit - 1;

    if (minLag >= maxLag) return PitchDetectionResult.silence;

    // 5. McLeod & Wyvill per-lobe key-maximum isolation after initial positive lobe.
    final peakIndices = <int>[];
    var maxPeakVal = double.negativeInfinity;
    var crossedZero = false;
    var lobeMaxIdx = -1;
    var lobeMaxVal = double.negativeInfinity;

    for (var tau = 1; tau < maxLag; tau++) {
      final val = _nsdfBuffer![tau];
      if (!crossedZero) {
        if (val <= 0.0) {
          crossedZero = true;
        }
        continue;
      }

      if (val > 0.0) {
        if (val > lobeMaxVal &&
            val >= _nsdfBuffer![tau - 1] &&
            val >= _nsdfBuffer![tau + 1]) {
          lobeMaxVal = val;
          lobeMaxIdx = tau;
        }
      } else if (lobeMaxIdx >= 0) {
        if (lobeMaxIdx >= minLag) {
          peakIndices.add(lobeMaxIdx);
          if (lobeMaxVal > maxPeakVal) {
            maxPeakVal = lobeMaxVal;
          }
        }
        lobeMaxIdx = -1;
        lobeMaxVal = double.negativeInfinity;
      }
    }
    if (lobeMaxIdx >= minLag && lobeMaxIdx < maxLag) {
      peakIndices.add(lobeMaxIdx);
      if (lobeMaxVal > maxPeakVal) {
        maxPeakVal = lobeMaxVal;
      }
    }

    if (peakIndices.isEmpty || maxPeakVal < cutoffClarity) {
      return PitchDetectionResult(
        frequency: 0.0,
        confidence: maxPeakVal.isFinite ? maxPeakVal.clamp(0.0, 1.0) : 0.0,
        periodSamples: 0.0,
        isSilence: true,
        noiseRatio: 1.0,
      );
    }

    // 6. First-Peak Thresholding: select FIRST peak >= threshold
    final threshold = maxPeakVal * peakThresholdRatio;
    var chosenLagIndex = -1;
    for (final idx in peakIndices) {
      if (_nsdfBuffer![idx] >= threshold) {
        chosenLagIndex = idx;
        break;
      }
    }

    if (chosenLagIndex < 1 || chosenLagIndex >= limit - 1) {
      return PitchDetectionResult.silence;
    }

    // 7. Parabolic interpolation for sub-sample accuracy
    final fit = getPeakOfPolynomialFit(
      _nsdfBuffer![chosenLagIndex - 1],
      _nsdfBuffer![chosenLagIndex],
      _nsdfBuffer![chosenLagIndex + 1],
      chosenLagIndex.toDouble(),
      1.0,
    );

    final fittedLag = fit.timeOrIndex;
    final clarity = fit.value.clamp(0.0, 1.0);

    if (fittedLag <= 0.0 || clarity < cutoffClarity) {
      return PitchDetectionResult.silence;
    }

    final frequency = sampleRate / fittedLag;
    if (frequency < frequencyMin || frequency > frequencyMax) {
      return PitchDetectionResult.silence;
    }

    return PitchDetectionResult(
      frequency: frequency,
      confidence: clarity,
      periodSamples: fittedLag,
      isSilence: false,
      noiseRatio: (1.0 - clarity).clamp(0.0, 1.0),
      harmonicEnergy: rms,
    );
  }

  @override
  void reset() {
    _nsdfBuffer?.fillRange(0, _nsdfBuffer!.length, 0.0);
  }
}
