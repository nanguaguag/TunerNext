import 'dart:isolate';
import 'dart:typed_data';
import '../../domain/models/dsp_enums.dart';
import '../correlation/auto_correlation.dart';
import '../correlation/correlation.dart';
import '../fft/fft.dart';
import '../pipeline/tuner_dsp_pipeline.dart';
import '../windowing/windowing.dart';

/// Single temporal snapshot in an offline audio analysis result.
class AnalysisFrame {
  const AnalysisFrame({
    required this.timeSeconds,
    required this.frequency,
    required this.confidence,
    required this.rms,
    required this.isSilence,
    this.isPartialWindow = false,
    this.spectrum,
    this.correlation,
    this.correlationZero = 0.5,
  });

  /// Time offset from audio start in seconds.
  final double timeSeconds;

  /// Detected fundamental frequency in Hertz (0.0 if unvoiced/silent).
  final double frequency;

  /// Periodicity clarity / confidence in `[0.0, 1.0]`.
  final double confidence;

  /// RMS amplitude level.
  final double rms;

  /// Whether this frame is considered silence.
  final bool isSilence;

  /// Whether zero padding was needed because the file ended inside this frame.
  final bool isPartialWindow;

  /// FFT magnitude spectrum (normalized `[0.0, 1.0]`).
  final Float32List? spectrum;

  /// Autocorrelation normalized curve.
  final Float32List? correlation;

  /// Zero level normalized offset in correlation curve.
  final double correlationZero;
}

/// Aggregated result of offline audio analysis across the entire audio buffer.
class OfflineAnalysisResult {
  const OfflineAnalysisResult({
    required this.frames,
    required this.durationSeconds,
    required this.sampleRate,
    required this.algorithm,
    required this.weightingMode,
  });

  final List<AnalysisFrame> frames;
  final double durationSeconds;
  final int sampleRate;
  final PitchAlgorithm algorithm;
  final AcousticWeightingMode weightingMode;

  /// Retrieves the closest [AnalysisFrame] at or near [timeSeconds].
  AnalysisFrame getFrameAt(double timeSeconds) {
    if (frames.isEmpty) {
      return AnalysisFrame(
        timeSeconds: timeSeconds,
        frequency: 0.0,
        confidence: 0.0,
        rms: 0.0,
        isSilence: true,
      );
    }
    final clampedTime = timeSeconds.clamp(0.0, durationSeconds);
    var low = 0;
    var high = frames.length - 1;

    while (low <= high) {
      final mid = (low + high) ~/ 2;
      final midTime = frames[mid].timeSeconds;
      if ((midTime - clampedTime).abs() < 0.005) {
        return frames[mid];
      } else if (midTime < clampedTime) {
        low = mid + 1;
      } else {
        high = mid - 1;
      }
    }
    final upper = low.clamp(0, frames.length - 1);
    final lower = (upper - 1).clamp(0, frames.length - 1);
    final dUpper = (frames[upper].timeSeconds - clampedTime).abs();
    final dLower = (frames[lower].timeSeconds - clampedTime).abs();
    return dLower <= dUpper ? frames[lower] : frames[upper];
  }

  /// Extracts ordered frequency samples (null for silence) suitable for pitch history plot.
  List<double?> extractFrequencies() {
    return frames
        .map((f) => (!f.isSilence && f.frequency > 0.0) ? f.frequency : null)
        .toList();
  }
}

/// Offline batch audio processor.
class OfflineAudioAnalyzer {
  const OfflineAudioAnalyzer();

  /// Analyzes complete float [samples] into [OfflineAnalysisResult] in a background [Isolate].
  static Future<OfflineAnalysisResult> analyze({
    required Float32List samples,
    required int sampleRate,
    int windowSize = 2048,
    int stride = 512,
    PitchAlgorithm algorithm = PitchAlgorithm.mpm,
    AcousticWeightingMode weightingMode = AcousticWeightingMode.none,
    WindowingFunction windowingFunction = WindowingFunction.hanning,
    int sensitivity = 70,
    int smootherOrder = 3,
    int numFaultyValues = 3,
    double mpmCutoffClarity = 0.45,
    double mpmPeakThresholdRatio = 0.85,
    int twmMaxHarmonics = 10,
    double twmInharmonicity = 0.0,
    double twmMaxMismatchError = 0.40,
    bool useMedianFilter = true,
    bool useOctaveJumpGate = true,
    bool includeSpectra = true,
  }) {
    return Isolate.run(
      () => _analyzeSync(
        samples: samples,
        sampleRate: sampleRate,
        windowSize: windowSize,
        stride: stride,
        algorithm: algorithm,
        weightingMode: weightingMode,
        windowingFunction: windowingFunction,
        sensitivity: sensitivity,
        smootherOrder: smootherOrder,
        numFaultyValues: numFaultyValues,
        mpmCutoffClarity: mpmCutoffClarity,
        mpmPeakThresholdRatio: mpmPeakThresholdRatio,
        twmMaxHarmonics: twmMaxHarmonics,
        twmInharmonicity: twmInharmonicity,
        twmMaxMismatchError: twmMaxMismatchError,
        useMedianFilter: useMedianFilter,
        useOctaveJumpGate: useOctaveJumpGate,
        includeSpectra: includeSpectra,
      ),
    );
  }

  static OfflineAnalysisResult _analyzeSync({
    required Float32List samples,
    required int sampleRate,
    required int windowSize,
    required int stride,
    required PitchAlgorithm algorithm,
    required AcousticWeightingMode weightingMode,
    required WindowingFunction windowingFunction,
    required int sensitivity,
    required int smootherOrder,
    required int numFaultyValues,
    required double mpmCutoffClarity,
    required double mpmPeakThresholdRatio,
    required int twmMaxHarmonics,
    required double twmInharmonicity,
    required double twmMaxMismatchError,
    required bool useMedianFilter,
    required bool useOctaveJumpGate,
    required bool includeSpectra,
  }) {
    final numSamples = samples.length;
    final durationSeconds = numSamples > 0 ? numSamples / sampleRate : 0.0;

    final pipeline = TunerDspPipeline(
      frameSize: windowSize,
      algorithm: algorithm,
      weightingMode: weightingMode,
      windowingFunction: windowingFunction,
      smootherOrder: smootherOrder,
      numFaultyValues: numFaultyValues,
      sensitivity: sensitivity,
      useMedianFilter: useMedianFilter,
      useOctaveJumpGate: useOctaveJumpGate,
      mpmCutoffClarity: mpmCutoffClarity,
      mpmPeakThresholdRatio: mpmPeakThresholdRatio,
      twmMaxHarmonics: twmMaxHarmonics,
      twmInharmonicity: twmInharmonicity,
      twmMaxMismatchError: twmMaxMismatchError,
    );

    final correlator = includeSpectra
        ? Correlation(windowSize, windowType: windowingFunction)
        : null;
    final autoCorrData = includeSpectra
        ? AutoCorrelationData(size: windowSize, dt: 1.0 / sampleRate)
        : null;

    final fft = includeSpectra ? FFT(windowSize) : null;
    final fftOut = includeSpectra ? Float32List(windowSize + 2) : null;
    final frame = Float32List(windowSize);
    final dcRemovedFrame = includeSpectra ? Float32List(windowSize) : null;
    final windowedInput = includeSpectra ? Float32List(windowSize) : null;
    final fftWindow = includeSpectra
        ? Windowing.getWindow(windowingFunction, windowSize)
        : null;

    final frames = <AnalysisFrame>[];

    final lastFullOffset = numSamples >= windowSize
        ? ((numSamples - windowSize) ~/ stride) * stride
        : -stride;
    final lastOffset = numSamples == 0
        ? -stride
        : (lastFullOffset < 0 || lastFullOffset + windowSize < numSamples)
        ? lastFullOffset + stride
        : lastFullOffset;

    for (var offset = 0; offset <= lastOffset; offset += stride) {
      final validSamples = (numSamples - offset).clamp(0, windowSize);
      var sum = 0.0;
      for (var i = 0; i < validSamples; i++) {
        final s = samples[offset + i];
        frame[i] = s;
        if (includeSpectra) {
          sum += s.isFinite ? s : 0.0;
        }
      }
      if (validSamples < windowSize) {
        frame.fillRange(validSamples, windowSize, 0.0);
      }

      final timeSec = (offset + validSamples / 2) / sampleRate;

      // Pipeline pitch result
      final res = pipeline.process(
        frame,
        sampleRate: sampleRate,
        hopSize: stride,
      );

      Float32List? spectrumAmps;
      Float32List? corrValues;
      var corrZero = 0.5;

      if (includeSpectra) {
        final mean = sum / windowSize;
        for (var i = 0; i < windowSize; i++) {
          dcRemovedFrame![i] = frame[i] - mean;
          windowedInput![i] = dcRemovedFrame[i] * fftWindow![i];
        }
        fft!.fftReal(windowedInput!, fftOut!);
        final numBins = windowSize ~/ 2 + 1;
        spectrumAmps = Float32List(numBins);
        var minVal = double.infinity;
        var maxVal = double.negativeInfinity;
        for (var i = 1; i < numBins; i++) {
          final re = fftOut[2 * i];
          final im = fftOut[2 * i + 1];
          final ampSqr = re * re + im * im;
          spectrumAmps[i] = ampSqr;
          if (ampSqr < minVal) minVal = ampSqr;
          if (ampSqr > maxVal) maxVal = ampSqr;
        }
        final range = maxVal - minVal;
        final scale = (range.isFinite && range > 1e-9) ? (1.0 / range) : 1.0;
        spectrumAmps[0] = 0.0;
        for (var i = 1; i < numBins; i++) {
          spectrumAmps[i] = ((spectrumAmps[i] - minVal) * scale).clamp(
            0.0,
            1.0,
          );
        }

        correlator!.correlateToData(
          dcRemovedFrame!,
          autoCorrData!,
          disableWindow: false,
        );
        corrValues = Float32List.fromList(autoCorrData.plotValuesNormalized);
        corrZero = autoCorrData.plotValuesNormalizedZero;
      }

      frames.add(
        AnalysisFrame(
          timeSeconds: timeSec,
          frequency: res.smoothedFrequency > 0
              ? res.smoothedFrequency
              : res.rawFrequency,
          confidence: res.confidence,
          rms: res.rms,
          isSilence: res.isSilence,
          isPartialWindow: validSamples < windowSize,
          spectrum: spectrumAmps,
          correlation: corrValues,
          correlationZero: corrZero,
        ),
      );
    }

    return OfflineAnalysisResult(
      frames: frames,
      durationSeconds: durationSeconds,
      sampleRate: sampleRate,
      algorithm: algorithm,
      weightingMode: weightingMode,
    );
  }
}
