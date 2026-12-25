import 'dart:math' as math;
import 'dart:typed_data';

import '../../domain/models/dsp_enums.dart';
import '../fft/fft.dart';
import '../fft/frequency_spectrum.dart';
import '../filters/acoustic_weighting.dart';
import '../filters/cents_pitch_smoother.dart';
import '../filters/pitch_temporal_filter.dart';
import '../filters/pitch_signal_quality.dart';
import '../pitch/accurate_spectrum_peak.dart';
import '../pitch/classic_pitch_detector.dart';
import '../pitch/harmonics.dart';
import '../pitch/inharmonicity_detector.dart';
import '../pitch/mcleod_pitch_method.dart';
import '../pitch/pitch_detector_interface.dart';
import '../pitch/pyin_pitch_detector.dart';
import '../pitch/two_way_mismatch.dart';

/// Records which engine supplied the accepted pitch before temporal smoothing.
enum PitchEstimateSource { selected, mpmBassFallback, twmOverride, twmBlend }

/// Encapsulates the output of a single analysis frame processed by [TunerDspPipeline].
class TunerPipelineResult {
  const TunerPipelineResult({
    required this.rawFrequency,
    required this.smoothedFrequency,
    required this.confidence,
    required this.rms,
    required this.isSilence,
    required this.algorithm,
    required this.executionTime,
    this.harmonicFrequencies = const [],
    this.estimatedInharmonicity = 0.0,
    this.phaseRefined = false,
    this.estimateSource = PitchEstimateSource.selected,
  });

  /// Raw instantaneous frequency in Hertz detected by the underlying engine.
  final double rawFrequency;

  /// Frequency after selective median, octave validation and adaptive cents smoothing.
  final double smoothedFrequency;

  /// Detection clarity / confidence metric in `[0.0, 1.0]`.
  final double confidence;

  /// Time-domain AC root-mean-square amplitude (DC bias removed).
  final double rms;

  /// True if frame is below silence threshold or contains no voiced tone.
  final bool isSilence;

  /// Pitch detection algorithm applied.
  final PitchAlgorithm algorithm;

  /// Wall-clock execution latency for processing the frame.
  final Duration executionTime;

  /// Spectral harmonic peak frequencies (Hz) extracted for this frame.
  final List<double> harmonicFrequencies;

  /// Auto-estimated Fletcher string stiffness coefficient $B \ge 0$.
  final double estimatedInharmonicity;

  /// True when Hybrid accepted a two-frame phase-vocoder estimate.
  final bool phaseRefined;
  final PitchEstimateSource estimateSource;

  /// Silent / unvoiced result constant.
  static const silence = TunerPipelineResult(
    rawFrequency: 0.0,
    smoothedFrequency: 0.0,
    confidence: 0.0,
    rms: 0.0,
    isSilence: true,
    algorithm: PitchAlgorithm.mpm,
    executionTime: Duration.zero,
  );
}

/// Facade coordinating the full DSP analysis chain:
///
/// ```
/// Input PCM Samples
///        │
///        ▼
/// [Finite PCM / DC Removal / AC RMS Check] ──(silent)──> Return Silence
///        │
///        ▼
/// [Acoustic Weighting] (A-Weighting / C-Weighting / Flat)
///        │
///        ▼
/// [Pitch Engine Dispatcher] (MPM / TWM / Classic / HybridJacobsen)
///        │
///        ▼
/// [Harmonic Spectral Refinement] (matching-pitch blend / harmonic identity)
///        │
///        ▼
/// [Unweighted Periodicity / Spectral Flatness Gate] ──(noise)──> Return Silence
///        │
///        ▼
/// [Octave Jump Gate] (Suppresses transient 2x/3x bow attacks)
///        │
///        ▼
/// [Selective Pitch Median] (continuous cents motion passes without delay)
///        │
///        ▼
/// [Adaptive Cents Smoother] (audio-time candidate validation and low-pass)
///        │
///        ▼
/// Output: TunerPipelineResult
/// ```
class TunerDspPipeline {
  /// Creates a configured [TunerDspPipeline].
  TunerDspPipeline({
    this.frameSize = 2048,
    this.algorithm = PitchAlgorithm.mpm,
    AcousticWeightingMode weightingMode = AcousticWeightingMode.none,
    WindowingFunction windowingFunction = WindowingFunction.hanning,
    this.useMedianFilter = true,
    this.useOctaveJumpGate = true,
    this.useSmoother = true,
    this.useSpectralRefinement = true,
    int smootherOrder = 3,
    int numFaultyValues = 3,
    this.frequencyMin = 16.0,
    this.frequencyMax = 20000.0,
    this.silenceThresholdRms = 1e-4,
    this.minConfidence = 0.25,
    this.maxNoiseRatio = 0.80,
    this.minPeriodicity = 0.6,
    this.maxSpectralFlatness = 0.5,
    this.sensitivity = 50,
    double mpmCutoffClarity = 0.45,
    double mpmPeakThresholdRatio = 0.85,
    int twmMaxHarmonics = 10,
    double twmInharmonicity = 0.0,
    double twmMaxMismatchError = 0.40,
  }) : _weightingMode = weightingMode,
       _weighting = AcousticWeighting.fromMode(weightingMode),
       _windowingFunction = windowingFunction,
       _smootherOrder = smootherOrder,
       _numFaultyValues = numFaultyValues < 1 ? 1 : numFaultyValues,
       _signalQuality = PitchSignalQuality(frameSize),
       _classicDetector = ClassicPitchDetector(frameSize: frameSize),
       _mpmDetector = McLeodPitchDetector(
         cutoffClarity: mpmCutoffClarity,
         peakThresholdRatio: mpmPeakThresholdRatio,
       ),
       _twmDetector = TwoWayMismatchDetector(
         maxHarmonics: twmMaxHarmonics,
         inharmonicity: twmInharmonicity,
         maxMismatchError: twmMaxMismatchError,
         windowType: windowingFunction,
       ),
       _pyinDetector = PyinPitchDetector(
         silenceThresholdRms: silenceThresholdRms,
       ),
       _medianFilter = PitchMedianFilter(),
       _octaveJumpGate = OctaveJumpGate(),
       _smoother = _buildSmoother(
         smootherOrder,
         numFaultyValues < 1 ? 1 : numFaultyValues,
       );

  static CentsPitchSmoother _buildSmoother(int order, int numFaultyValues) {
    final safeCount = numFaultyValues < 1 ? 1 : numFaultyValues;
    return CentsPitchSmoother(
      order: order,
      minCandidateCount: safeCount,
      confirmationSeconds: safeCount == 1 ? 0.0 : 0.02,
    );
  }

  /// Number of PCM samples required per analysis frame.
  int frameSize;

  /// Active pitch detection algorithm.
  PitchAlgorithm algorithm;

  /// Active frequency weighting mode.
  AcousticWeightingMode _weightingMode;
  AcousticWeighting _weighting;

  /// Active spectral windowing function.
  WindowingFunction _windowingFunction;

  /// Whether selective 3-tap median filtering of large impulses is enabled.
  bool useMedianFilter;

  /// Whether octave jump fold-back gate is enabled.
  bool useOctaveJumpGate;

  /// Whether motion-adaptive cents smoothing and time-based validation is enabled.
  bool useSmoother;

  /// Blend matching candidates over 200–400 Hz, prefer spectra above 400 Hz,
  /// and resolve supported 2x/3x/4x disagreements. Both crossover frequencies
  /// are in Hz; TWM already provides spectra. Disable for a time-only comparison.
  final bool useSpectralRefinement;

  /// Stationary smoothing strength; each order above one adds 10 ms time constant.
  int _smootherOrder;

  /// Number of consistent observations required before jumping to a new pitch.
  int _numFaultyValues;

  /// Minimum allowable frequency in Hertz.
  final double frequencyMin;

  /// Maximum allowable frequency in Hertz.
  final double frequencyMax;

  /// AC RMS threshold below which signals are deemed silent.
  final double silenceThresholdRms;

  /// Minimum detection clarity / confidence required to treat a frame as voiced pitch.
  final double minConfidence;

  /// Maximum acceptable non-periodic noise ratio before rejecting frame as turbulent noise.
  final double maxNoiseRatio;

  /// Minimum exact unweighted NSDF near the candidate period, in [0, 1].
  /// 0.6 corresponds approximately to a 1.8 dB periodic-to-white-noise ratio
  /// for a stationary additive-noise tone. It rejects noise even when a
  /// spectral engine assigns high harmonic-match confidence.
  final double minPeriodicity;

  /// Maximum Hann power-spectrum flatness, in [0, 1]. Default 0.5 rejects
  /// broadband noise (single-frame Gaussian noise averages about 0.56).
  /// Periodicity is also required because colored noise can have low flatness.
  final double maxSpectralFlatness;

  /// User sensitivity threshold [0, 100]. Higher values detect weaker acoustic signals.
  int sensitivity;

  PitchSignalQuality _signalQuality;
  ClassicPitchDetector _classicDetector;
  McLeodPitchDetector _mpmDetector;
  TwoWayMismatchDetector _twmDetector;
  final PyinPitchDetector _pyinDetector;
  final Harmonics _harmonics = Harmonics();
  final InharmonicityDetector _inharmonicityDetector = InharmonicityDetector();
  FrequencySpectrum? _harmonicsSpectrum;
  FFT? _jacobsenFft;
  FrequencySpectrum? _jacobsenSpectrum;
  FrequencySpectrum? _previousPhaseSpectrum;
  int? _previousPhaseFrameStart;
  int? _previousPhaseSampleRate;
  bool _phaseRefinedThisFrame = false;
  final PitchMedianFilter _medianFilter;
  final OctaveJumpGate _octaveJumpGate;
  CentsPitchSmoother _smoother;

  AcousticWeightingMode get weightingMode => _weightingMode;
  AcousticWeighting get acousticWeighting => _weighting;
  WindowingFunction get windowingFunction => _windowingFunction;
  int get smootherOrder => _smootherOrder;
  int get numFaultyValues => _numFaultyValues;
  McLeodPitchDetector get mpmDetector => _mpmDetector;
  TwoWayMismatchDetector get twmDetector => _twmDetector;

  /// Switches the active pitch algorithm at runtime.
  void setAlgorithm(PitchAlgorithm newAlgorithm) {
    if (algorithm != newAlgorithm) {
      algorithm = newAlgorithm;
      reset();
    }
  }

  /// Updates the analysis frame size and rebuilds detectors that cache it.
  void setFrameSize(int newFrameSize) {
    if (newFrameSize <= 0 || frameSize == newFrameSize) return;
    final detector = _classicDetector;
    frameSize = newFrameSize;
    _signalQuality = PitchSignalQuality(newFrameSize);
    _classicDetector = ClassicPitchDetector(
      frameSize: newFrameSize,
      silenceThresholdRms: detector.silenceThresholdRms,
      subharmonicsTolerance: detector.subharmonicsTolerance,
      subharmonicPeakRatio: detector.subharmonicPeakRatio,
    );
    _jacobsenFft = null;
    _jacobsenSpectrum = null;
    _previousPhaseSpectrum = null;
    _harmonicsSpectrum = null;
    reset();
  }

  /// Updates the spectral windowing function.
  void setWindowingFunction(WindowingFunction func) {
    if (_windowingFunction != func) {
      _windowingFunction = func;
      _previousPhaseSpectrum = null;
      _twmDetector = TwoWayMismatchDetector(
        maxHarmonics: _twmDetector.maxHarmonics,
        inharmonicity: _twmDetector.inharmonicity,
        maxMismatchError: _twmDetector.maxMismatchError,
        windowType: func,
      );
    }
  }

  /// Updates the acoustic weighting mode.
  void setWeightingMode(AcousticWeightingMode mode) {
    if (_weightingMode != mode) {
      _weightingMode = mode;
      _weighting = AcousticWeighting.fromMode(mode);
    }
  }

  /// Updates the smoothing buffer order atomically.
  void setSmootherOrder(int order) {
    if (_smootherOrder != order) {
      final next = _buildSmoother(order, _numFaultyValues);
      _smootherOrder = order;
      _smoother = next;
    }
  }

  /// Updates the number of similar observations required to jump to a new pitch.
  void setNumFaultyValues(int count) {
    final safeCount = count < 1 ? 1 : count;
    if (_numFaultyValues != safeCount) {
      final next = _buildSmoother(_smootherOrder, safeCount);
      _numFaultyValues = safeCount;
      _smoother = next;
    }
  }

  /// Updates detection sensitivity [0, 100].
  void setSensitivity(int value) {
    sensitivity = value.clamp(0, 100);
  }

  /// Updates McLeod Pitch Method internal parameters at runtime.
  void setMpmParameters({double? cutoffClarity, double? peakThresholdRatio}) {
    final newClarity = cutoffClarity ?? _mpmDetector.cutoffClarity;
    final newRatio = peakThresholdRatio ?? _mpmDetector.peakThresholdRatio;
    _mpmDetector = McLeodPitchDetector(
      cutoffClarity: newClarity,
      peakThresholdRatio: newRatio,
    );
  }

  /// Updates Two-Way Mismatch internal parameters at runtime.
  void setTwmParameters({
    int? maxHarmonics,
    double? inharmonicity,
    double? maxMismatchError,
  }) {
    final newHarmonics = maxHarmonics ?? _twmDetector.maxHarmonics;
    final newInharmonicity = inharmonicity ?? _twmDetector.inharmonicity;
    final newMismatch = maxMismatchError ?? _twmDetector.maxMismatchError;
    _twmDetector = TwoWayMismatchDetector(
      maxHarmonics: newHarmonics,
      inharmonicity: newInharmonicity,
      maxMismatchError: newMismatch,
      windowType: _windowingFunction,
    );
  }

  /// Updates filter gate bypass switches at runtime.
  void setFilterSwitches({
    bool? useMedianFilter,
    bool? useOctaveJumpGate,
    bool? useSmoother,
  }) {
    if (useMedianFilter != null) this.useMedianFilter = useMedianFilter;
    if (useOctaveJumpGate != null) this.useOctaveJumpGate = useOctaveJumpGate;
    if (useSmoother != null) this.useSmoother = useSmoother;
  }

  /// Maps physical signal energy to a normalized 0-100 perceptual logarithmic level.
  /// 1:1 mathematical parity with Kotlin `FrequencyEvaluator.transformEnergyToLevelFrom0To100`.
  static double transformEnergyToLevelFrom0To100(double energy) {
    const minValue = 1e-7;
    const minLevel = -7.0; // log10(1e-7)
    const maxLevel = -2.0; // log10(1e-2)
    final clampedEnergy = math.max(energy, minValue);
    final energyLevel = math.log(clampedEnergy) / math.ln10;
    return (100.0 * (energyLevel - minLevel) / (maxLevel - minLevel)).clamp(
      0.0,
      100.0,
    );
  }

  /// Selects the underlying [PitchDetector] matching [algorithm].
  PitchDetector get _activeDetector {
    switch (algorithm) {
      case PitchAlgorithm.mpm:
        return _mpmDetector;
      case PitchAlgorithm.twm:
        return _twmDetector;
      case PitchAlgorithm.classic:
      case PitchAlgorithm.hybridJacobsen:
        return _classicDetector;
      case PitchAlgorithm.pyin:
        return _pyinDetector;
    }
  }

  double _measurePeriodicity(
    double periodSamples,
    int sampleRate, {
    bool allowLowFrequency = false,
  }) {
    final unweighted = allowLowFrequency
        ? _signalQuality.lowFrequencyPeriodicity(periodSamples)
        : _signalQuality.periodicity(periodSamples);
    if (_weightingMode == AcousticWeightingMode.none) {
      return unweighted;
    }
    final weighted = _signalQuality.weightedPeriodicity(
      periodSamples,
      _weighting,
      sampleRate,
      allowLowFrequency: allowLowFrequency,
    );
    return math.max(unweighted, weighted);
  }

  PitchDetectionResult _refineWithJacobsen(
    PitchDetectionResult coarse,
    Float32List samples,
    int sampleRate,
    int hop,
    int? frameStartSample,
  ) {
    if (coarse.isSilence ||
        coarse.frequency <= 0 ||
        !coarse.frequency.isFinite) {
      return coarse;
    }
    final n = samples.length;
    if (_jacobsenFft == null || _jacobsenFft!.size != n) {
      _jacobsenFft = FFT(n);
      _jacobsenSpectrum = FrequencySpectrum(n ~/ 2 + 1, sampleRate / n);
    }
    if (_jacobsenSpectrum!.df != sampleRate / n) {
      _jacobsenSpectrum = FrequencySpectrum(n ~/ 2 + 1, sampleRate / n);
      _previousPhaseSpectrum = null;
    }

    // Jacobsen 3-bin estimator requires an unwindowed (rectangular) DFT.
    final spec = _jacobsenSpectrum!;
    _jacobsenFft!.fftReal(samples, spec.spectrum);
    spec.computeAmplitudeSpectrumSquared();

    final phaseAvailable =
        frameStartSample != null &&
        _previousPhaseSpectrum != null &&
        _previousPhaseSampleRate == sampleRate &&
        _previousPhaseFrameStart != null &&
        frameStartSample - _previousPhaseFrameStart! == hop;
    final previous = phaseAvailable ? _previousPhaseSpectrum : null;
    if (frameStartSample != null) {
      final saved = FrequencySpectrum(spec.size, spec.df);
      saved.spectrum.setAll(0, spec.spectrum);
      _previousPhaseSpectrum = saved;
      _previousPhaseFrameStart = frameStartSample;
      _previousPhaseSampleRate = sampleRate;
    } else {
      _previousPhaseSpectrum = null;
    }

    final df = spec.df;
    if (df <= 0) return coarse;
    final power = spec.amplitudeSpectrumSquared;
    var maxPower = 0.0;
    for (var b = 1; b <= spec.size - 2; b++) {
      if (power[b] > maxPower) maxPower = power[b];
    }

    final targetBin = (coarse.frequency / df).round().clamp(1, spec.size - 2);
    final searchStart = math.max(1, targetBin - 2);
    final searchEnd = math.min(spec.size - 2, targetBin + 2);
    var bestBin = targetBin;
    var bestPower = power[targetBin];
    for (var b = searchStart; b <= searchEnd; b++) {
      final p = power[b];
      if (p > bestPower) {
        bestPower = p;
        bestBin = b;
      }
    }

    if (bestPower < maxPower * 0.01 ||
        bestPower < power[bestBin - 1] ||
        bestPower < power[bestBin + 1]) {
      return coarse;
    }

    final estimator = AccurateSpectrumPeakFrequency(
      spec1: previous ?? spec,
      spec2: previous == null ? null : spec,
      timeShiftBetweenSpecs: previous == null ? 0 : hop / sampleRate,
      useJacobsen: true,
    );
    final refinedFreq = estimator.getFrequency(bestBin);
    if (!refinedFreq.isFinite ||
        (refinedFreq - bestBin * df).abs() > 0.55 * df ||
        refinedFreq < frequencyMin ||
        refinedFreq > math.min(frequencyMax, sampleRate / 2)) {
      return coarse;
    }
    final centsDiff =
        (1200 * math.log(refinedFreq / coarse.frequency) / math.ln2).abs();
    if (centsDiff > 45.0) {
      return coarse;
    }
    _phaseRefinedThisFrame = previous != null;
    return PitchDetectionResult(
      frequency: refinedFreq,
      periodSamples: sampleRate / refinedFreq,
      confidence: coarse.confidence,
      noiseRatio: coarse.noiseRatio,
      harmonicEnergy: coarse.harmonicEnergy,
      inharmonicity: coarse.inharmonicity,
      isSilence: false,
    );
  }

  /// Processes an audio frame and returns complete analysis telemetry.
  /// [hopSize] is the actual advance between consecutive analysis frames.
  /// Standalone callers default to a quarter-window hop; audio workers and
  /// offline analysis pass their configured stride explicitly.
  TunerPipelineResult process(
    Float32List samples, {
    required int sampleRate,
    int? hopSize,
    int? frameStartSample,
  }) {
    final stopwatch = Stopwatch()..start();
    _phaseRefinedThisFrame = false;

    final hop = hopSize ?? math.max(1, frameSize ~/ 4);
    if (samples.length < frameSize || sampleRate <= 0 || hop <= 0) {
      return _unpitched(stopwatch);
    }

    // Step 1: finite PCM, DC removal, AC energy and dynamic sensitivity.
    if (!_signalQuality.prepare(samples)) {
      return _unpitched(stopwatch);
    }
    final rms = _signalQuality.rms;
    final energy = rms * rms;
    final energyLevel = transformEnergyToLevelFrom0To100(energy);
    final requiredEnergyLevel = (100 - sensitivity - 0.0001).clamp(0.0, 100.0);

    if (rms < silenceThresholdRms || energyLevel < requiredEnergyLevel) {
      return _unpitched(stopwatch, rms: rms);
    }

    // Step 2: Pitch Detection Engine Dispatch
    var detection = _activeDetector.detectPitch(
      samples: _signalQuality.samples,
      sampleRate: sampleRate,
      frequencyMin: frequencyMin,
      frequencyMax: frequencyMax,
      weighting: _weighting,
    );
    var estimateSource = PitchEstimateSource.selected;

    if (algorithm == PitchAlgorithm.twm) {
      final subRayleighLimit = 2.5 * sampleRate / frameSize;
      final needsBassRescue =
          detection.isSilence ||
          (detection.frequency > 0 &&
              detection.frequency < subRayleighLimit &&
              _measurePeriodicity(
                    sampleRate / detection.frequency,
                    sampleRate,
                    allowLowFrequency: true,
                  ) <
                  0.72);
      if (needsBassRescue && frequencyMin < subRayleighLimit) {
        final fallback = _mpmDetector.detectPitch(
          samples: _signalQuality.samples,
          sampleRate: sampleRate,
          frequencyMin: frequencyMin,
          frequencyMax: math.min(frequencyMax, subRayleighLimit),
          weighting: _weighting,
        );
        if (!fallback.isSilence &&
            fallback.frequency > 0 &&
            fallback.frequency < subRayleighLimit) {
          detection = fallback;
          estimateSource = PitchEstimateSource.mpmBassFallback;
        }
      }
    }

    if (algorithm == PitchAlgorithm.hybridJacobsen && !detection.isSilence) {
      detection = _refineWithJacobsen(
        detection,
        _signalQuality.samples,
        sampleRate,
        hop,
        frameStartSample,
      );
    }

    // High-frequency spectral refinement: blend matching harmonics over 200-400 Hz,
    // prefer spectra >= 400 Hz for high-register signals, stabilize 80-200 Hz jitter,
    // and resolve genuine octave/harmonic disagreements without letting a TWM
    // sub-octave error or higher harmonic hijack a clear low fundamental (< 350 Hz).
    // Also rescues high-register pure tones (e.g. whistling with mild breath hiss)
    // if a time-domain detector briefly drops below its clarity cutoff while TWM
    // sees a strong narrowband tonal peak.
    if (useSpectralRefinement && algorithm != PitchAlgorithm.twm) {
      final spectral = _twmDetector.detectPitch(
        samples: _signalQuality.samples,
        sampleRate: sampleRate,
        frequencyMin: frequencyMin,
        frequencyMax: frequencyMax,
        weighting: _weighting,
      );

      if (!spectral.isSilence &&
          spectral.frequency.isFinite &&
          spectral.confidence >= minConfidence &&
          spectral.noiseRatio <= maxNoiseRatio) {
        final specPeriodicity = _measurePeriodicity(
          sampleRate / spectral.frequency,
          sampleRate,
          allowLowFrequency: true,
        );

        if (detection.isSilence) {
          if (spectral.frequency >= 400.0 &&
              spectral.confidence >= 0.75 &&
              spectral.noiseRatio <= 0.25 &&
              specPeriodicity >= minPeriodicity) {
            estimateSource = PitchEstimateSource.twmOverride;
            detection = PitchDetectionResult(
              frequency: spectral.frequency,
              periodSamples: sampleRate / spectral.frequency,
              confidence: spectral.confidence,
              noiseRatio: spectral.noiseRatio,
              harmonicEnergy: spectral.harmonicEnergy,
              inharmonicity: spectral.inharmonicity,
              isSilence: false,
            );
          }
        } else {
          final lower = math.min(detection.frequency, spectral.frequency);
          final higher = math.max(detection.frequency, spectral.frequency);
          final multiple = lower.isFinite && higher.isFinite && lower > 0
              ? (higher / lower).round()
              : 0;
          final harmonicDisagreement =
              multiple >= 2 &&
              multiple <= 4 &&
              (1200 * math.log(higher / (multiple * lower)) / math.ln2).abs() <=
                  TwoWayMismatchDetector.harmonicMatchToleranceCents;
          final sameIdentity =
              lower > 0 &&
              lower.isFinite &&
              higher.isFinite &&
              (1200 * math.log(higher / lower) / math.ln2).abs() <=
                  TwoWayMismatchDetector.harmonicMatchToleranceCents;

          final detPeriodicity = _measurePeriodicity(
            sampleRate / detection.frequency,
            sampleRate,
            allowLowFrequency: true,
          );
          final isSpectralLowerHarmonic =
              harmonicDisagreement && spectral.frequency < detection.frequency;
          final confidentHigherFundamental =
              isSpectralLowerHarmonic &&
              detection.confidence >= 0.98 &&
              detPeriodicity >= 0.95;

          final allowOverride =
              (spectral.frequency >= 400.0 &&
                  specPeriodicity >= minPeriodicity &&
                  (detection.frequency >= 350.0 ||
                      (detPeriodicity < 0.75 &&
                          spectral.confidence > detection.confidence))) ||
              (sameIdentity &&
                  spectral.frequency > 200.0 &&
                  specPeriodicity >= minPeriodicity) ||
              (isSpectralLowerHarmonic &&
                  !confidentHigherFundamental &&
                  spectral.confidence >= 0.70 &&
                  specPeriodicity >= detPeriodicity - 0.05 &&
                  specPeriodicity >= minPeriodicity) ||
              (!harmonicDisagreement &&
                  spectral.frequency >= 80.0 &&
                  spectral.frequency <= 200.0 &&
                  (higher / lower) <= 1.10 &&
                  specPeriodicity >= minPeriodicity &&
                  (specPeriodicity >= detPeriodicity + 0.05 ||
                      (spectral.confidence >= 0.70 && detPeriodicity < 0.85)));

          if (allowOverride) {
            var refined = spectral.frequency;
            final bool blended;
            if (sameIdentity &&
                spectral.frequency > 200.0 &&
                spectral.frequency < 400.0) {
              final weight = ((spectral.frequency - 200) / 200).clamp(0.0, 1.0);
              refined = math.exp(
                (1 - weight) * math.log(detection.frequency) +
                    weight * math.log(spectral.frequency),
              );
              estimateSource = PitchEstimateSource.twmBlend;
              blended = true;
            } else {
              estimateSource = PitchEstimateSource.twmOverride;
              blended = false;
            }
            detection = PitchDetectionResult(
              frequency: refined,
              periodSamples: sampleRate / refined,
              confidence: blended
                  ? math.max(detection.confidence, spectral.confidence)
                  : spectral.confidence,
              noiseRatio: blended
                  ? math.min(detection.noiseRatio, spectral.noiseRatio)
                  : spectral.noiseRatio,
              harmonicEnergy: spectral.harmonicEnergy,
              inharmonicity: spectral.inharmonicity,
              isSilence: false,
            );
          }
        }
      }
    }

    final isUnvoicedOrNoise =
        detection.isSilence ||
        detection.frequency <= 0.0 ||
        !detection.frequency.isFinite ||
        detection.frequency < frequencyMin ||
        detection.frequency > math.min(frequencyMax, sampleRate / 2) ||
        !detection.confidence.isFinite ||
        !detection.noiseRatio.isFinite ||
        detection.confidence < minConfidence ||
        detection.noiseRatio > maxNoiseRatio;

    if (isUnvoicedOrNoise) {
      return _unpitched(stopwatch, rms: rms);
    }

    // Engine confidence is not independent acoustic evidence (e.g. TWM).
    // Verify periodicity (weighted when weighting is enabled) and spectral flatness.
    final periodSamples = sampleRate / detection.frequency;
    final flatness = _signalQuality.spectralFlatness();
    final bool passesQualityGate;
    if (periodSamples <= frameSize / 2) {
      final periodicity = _measurePeriodicity(periodSamples, sampleRate);
      passesQualityGate =
          periodicity >= minPeriodicity && flatness <= maxSpectralFlatness;
    } else if (periodSamples <= frameSize * 0.80) {
      final lowPeriodicity = _measurePeriodicity(
        periodSamples,
        sampleRate,
        allowLowFrequency: true,
      );
      passesQualityGate = lowPeriodicity >= 0.72 && flatness <= 0.25;
    } else {
      passesQualityGate = false;
    }
    if (!passesQualityGate) {
      return _unpitched(stopwatch, rms: rms);
    }

    // Step 3: Post-processing filtering chain
    var freq = detection.frequency;

    // 3a: Octave Jump Gate
    if (useOctaveJumpGate) {
      freq = _octaveJumpGate.filter(freq);
    }

    if (useMedianFilter) {
      freq = _medianFilter.filter(freq, bypassContinuousMotion: true);
    }

    // 3b: Log-pitch impulse guard and motion-adaptive smoothing. Continuous
    // valid motion is not delayed by a running three-sample median.
    final smoothed = _smoother.filter(
      freq,
      elapsedSeconds: hop / sampleRate,
      rejectOutliers: useSmoother,
      smooth: useSmoother,
      observationFrequency: detection.frequency,
    );

    final specLen = frameSize ~/ 2 + 1;
    final df = sampleRate / frameSize;
    if (_harmonicsSpectrum == null ||
        _harmonicsSpectrum!.spectrum.length != specLen * 2 ||
        (_harmonicsSpectrum!.df - df).abs() > 1e-9) {
      _harmonicsSpectrum = FrequencySpectrum(specLen, df);
    }
    final harmonicsSpec = _harmonicsSpectrum!;
    _signalQuality.copyLastHannSpectrumTo(harmonicsSpec);
    final baseFreq = smoothed > 0 ? smoothed : detection.frequency;
    findHarmonics(
      outHarmonics: _harmonics,
      baseFrequency: baseFreq,
      frequencyMin: frequencyMin,
      frequencyMax: math.min(frequencyMax, sampleRate * 0.45),
      spectrum: harmonicsSpec,
    );
    final harmonicFreqs = _harmonics.toSortedFrequencies();
    final estimatedB = _inharmonicityDetector.computeStiffnessFactorB(
      _harmonics,
      weighting: _weighting,
    );

    return TunerPipelineResult(
      rawFrequency: detection.frequency,
      smoothedFrequency: smoothed,
      confidence: detection.confidence,
      rms: rms,
      isSilence: false,
      algorithm: algorithm,
      executionTime: stopwatch.elapsed,
      harmonicFrequencies: harmonicFreqs,
      estimatedInharmonicity: estimatedB,
      phaseRefined: _phaseRefinedThisFrame,
      estimateSource: estimateSource,
    );
  }

  TunerPipelineResult _unpitched(Stopwatch stopwatch, {double rms = 0}) {
    // A noise/silence gap starts a new pitch segment, including a one-frame gap.
    // Never let pre-gap smoothing history suppress the next legitimate onset.
    reset();
    return TunerPipelineResult(
      rawFrequency: 0,
      smoothedFrequency: 0,
      confidence: 0,
      rms: rms,
      isSilence: true,
      algorithm: algorithm,
      executionTime: stopwatch.elapsed,
    );
  }

  /// Resets all internal detector states, filters, and smoothing buffers.
  void reset() {
    _previousPhaseSpectrum = null;
    _previousPhaseFrameStart = null;
    _previousPhaseSampleRate = null;
    _phaseRefinedThisFrame = false;
    _classicDetector.reset();
    _mpmDetector.reset();
    _twmDetector.reset();
    _pyinDetector.reset();
    _medianFilter.reset();
    _octaveJumpGate.reset();
    _smoother.reset();
  }
}
