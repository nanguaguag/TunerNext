import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/material.dart';

import '../core/constants/acoustic_constants.dart';
import '../data/preferences/app_preferences.dart';
import '../domain/models/dsp_enums.dart';
import '../ui/plot/line_coordinates.dart';
import 'audio_messages.dart';
import 'audio_processing_isolate.dart';
import 'audio_ring_buffer.dart';
import 'audio_source_interface.dart';
import 'microphone_audio_source.dart';
import 'mock_audio_source.dart';
import 'wave_writer.dart';

/// Top-level coordinator tying together microphone input, the background DSP isolate,
/// real-time telemetry distribution, and WAV recording buffers.
class AudioPipelineCoordinator {
  AudioPipelineCoordinator({
    int sampleRate = AcousticConstants.defaultSampleRate,
    this.audioSourceFactory,
    PermissionService? permissionService,
    this.silenceWatchdogSamples,
    this.analysisStallTimeout = const Duration(seconds: 5),
  }) : _activeSampleRate = sampleRate,
       _permissionService =
           permissionService ?? const PluginPermissionService(),
       _waveRingBuffer = AudioRingBuffer(
         capacity: sampleRate * 10,
       ); // 10s ring buffer

  int _activeSampleRate;
  int get sampleRate => _activeSampleRate;
  final AudioSource Function(int sampleRate)? audioSourceFactory;
  final PermissionService _permissionService;

  /// Number of consecutive exact-zero samples before raising the hardware-mute watchdog warning.
  /// Defaults to 3 seconds at the active sample rate when null.
  final int? silenceWatchdogSamples;
  final Duration analysisStallTimeout;
  AudioRingBuffer _waveRingBuffer;
  Timer? _analysisStallTimer;
  DateTime? _lastAnalysisAt;

  AudioProcessingIsolate? _isolate;
  AudioSource? _audioSource;
  StreamSubscription<Float32List>? _sampleSubscription;
  StreamSubscription<AudioSourceState>? _sourceStateSubscription;
  StreamSubscription<int>? _sampleRateSubscription;
  StreamSubscription<AudioAnalysisResult>? _resultSubscription;
  StreamSubscription<AudioAnalysisResult>? _uiResultSubscription;
  StreamSubscription<WorkerErrorMessage>? _workerErrorSubscription;

  bool _isRunning = false;
  bool _isStarting = false;
  bool get isRunning => _isRunning;
  int get droppedAnalysisSamples => _isolate?.droppedSampleCount ?? 0;
  AudioSourceError? _lastError;
  AudioSourceError? get lastError => _lastError;
  int _consecutiveZeroSamples = 0;
  bool _isHardwareMuted = false;
  bool get isHardwareMuted => _isHardwareMuted;

  int _waveWriterDuration = 1;
  PitchAlgorithm? _lastAlgorithm;
  AcousticWeightingMode? _lastWeightingMode;
  int? _lastWindowSize;
  WindowingFunction? _lastWindowingFunction;
  int? _lastStride;
  int? _lastSensitivity;
  int? _lastSmootherOrder;
  int? _lastNumFaultyValues;
  bool? _lastUseMedianFilter;
  bool? _lastUseOctaveJumpGate;
  bool? _lastScientificMode;
  double? _lastMpmCutoffClarity;
  double? _lastMpmPeakThresholdRatio;
  int? _lastTwmMaxHarmonics;
  double? _lastTwmInharmonicity;
  double? _lastTwmMaxMismatchError;

  final StreamController<AudioAnalysisResult> _analysisStreamController =
      StreamController<AudioAnalysisResult>.broadcast();
  Stream<AudioAnalysisResult> get analysisStream =>
      _analysisStreamController.stream;

  final StreamController<AudioAnalysisResult> _uiAnalysisStreamController =
      StreamController<AudioAnalysisResult>.broadcast();
  Stream<AudioAnalysisResult> get uiAnalysisStream =>
      _uiAnalysisStreamController.stream;

  final StreamController<AudioSourceError?> _errorStreamController =
      StreamController<AudioSourceError?>.broadcast();
  Stream<AudioSourceError?> get errorStream => _errorStreamController.stream;

  final StreamController<bool> _hardwareMutedController =
      StreamController<bool>.broadcast();
  Stream<bool> get hardwareMutedStream => _hardwareMutedController.stream;

  Future<bool> openPermissionSettings() => _permissionService.openAppSettings();

  void _setHardwareMuted(bool muted) {
    if (_isHardwareMuted != muted) {
      _isHardwareMuted = muted;
      if (!_hardwareMutedController.isClosed) {
        _hardwareMutedController.add(muted);
      }
    }
  }

  void _updateSilenceWatchdog(Float32List chunk) {
    var allZero = true;
    for (var i = 0; i < chunk.length; i++) {
      if (chunk[i] != 0.0) {
        allZero = false;
        break;
      }
    }
    if (allZero) {
      _consecutiveZeroSamples += chunk.length;
      final threshold = silenceWatchdogSamples ?? (_activeSampleRate * 3);
      if (threshold > 0 && _consecutiveZeroSamples >= threshold) {
        _setHardwareMuted(true);
      }
    } else {
      _consecutiveZeroSamples = 0;
      _setHardwareMuted(false);
    }
  }

  void _applyNegotiatedSampleRate(int nextRate) {
    if (nextRate <= 0) return;
    if (nextRate == _activeSampleRate) {
      _isolate?.clearPendingSamples();
      _isolate?.reset();
      return;
    }
    _activeSampleRate = nextRate;
    _waveRingBuffer = AudioRingBuffer(capacity: nextRate * 10);
    _isolate?.clearPendingSamples();
    _isolate?.configure(sampleRate: nextRate);
  }

  void _setError(AudioSourceError? error) {
    _lastError = error;
    if (!_errorStreamController.isClosed) {
      _errorStreamController.add(error);
    }
  }

  void _failProcessing(String message) {
    if (!_isRunning || _lastError is AudioProcessingFailedError) return;
    _isRunning = false;
    _setError(AudioProcessingFailedError(message));
    unawaited(stop());
  }

  void _startAnalysisWatchdog() {
    _analysisStallTimer?.cancel();
    if (analysisStallTimeout <= Duration.zero) return;
    _lastAnalysisAt = DateTime.now();
    final interval = analysisStallTimeout < const Duration(seconds: 1)
        ? analysisStallTimeout ~/ 2
        : const Duration(seconds: 1);
    _analysisStallTimer = Timer.periodic(interval, (_) {
      if (_isRunning && _audioSource?.state == AudioSourceState.recording) {
        final last = _lastAnalysisAt;
        if (last != null &&
            DateTime.now().difference(last) > analysisStallTimeout) {
          _failProcessing('Audio analysis stopped producing frames');
        }
      }
    });
  }

  int _computeStride(AppPreferences preferences) {
    return (preferences.windowSize * (1.0 - preferences.overlapPercent / 100.0))
        .round()
        .clamp(1, preferences.windowSize);
  }

  void _cachePreferences(AppPreferences preferences, int stride) {
    _waveWriterDuration = preferences.waveWriterDuration;
    _lastAlgorithm = preferences.pitchAlgorithm;
    _lastWeightingMode = preferences.acousticWeighting;
    _lastWindowSize = preferences.windowSize;
    _lastWindowingFunction = preferences.windowingFunction;
    _lastStride = stride;
    _lastSensitivity = preferences.sensitivity;
    _lastSmootherOrder = preferences.numMovingAverage;
    _lastNumFaultyValues = preferences.pitchHistoryNumFaultyValues;
    _lastUseMedianFilter = preferences.medianFilter;
    _lastUseOctaveJumpGate = preferences.octaveJumpGate;
    _lastScientificMode = preferences.scientificMode;
    _lastMpmCutoffClarity = preferences.mpmCutoffClarity;
    _lastMpmPeakThresholdRatio = preferences.mpmPeakThresholdRatio;
    _lastTwmMaxHarmonics = preferences.twmMaxHarmonics;
    _lastTwmInharmonicity = preferences.twmInharmonicity;
    _lastTwmMaxMismatchError = preferences.twmMaxMismatchError;
  }

  void _clearCachedPreferences() {
    _lastAlgorithm = null;
    _lastWeightingMode = null;
    _lastWindowSize = null;
    _lastWindowingFunction = null;
    _lastStride = null;
    _lastSensitivity = null;
    _lastSmootherOrder = null;
    _lastNumFaultyValues = null;
    _lastUseMedianFilter = null;
    _lastUseOctaveJumpGate = null;
    _lastScientificMode = null;
    _lastMpmCutoffClarity = null;
    _lastMpmPeakThresholdRatio = null;
    _lastTwmMaxHarmonics = null;
    _lastTwmInharmonicity = null;
    _lastTwmMaxMismatchError = null;
  }

  /// Starts the end-to-end audio pipeline.
  ///
  /// Spawns the background Isolate and starts audio capture (or [MockAudioSource]
  /// when [forceMock] is true). Hardware/permission failures are surfaced via
  /// [errorStream] and [lastError] instead of silently falling back to mock audio.
  Future<void> start({
    required AppPreferences preferences,
    bool forceMock = false,
  }) async {
    if (_isRunning || _isStarting) return;
    _isStarting = true;

    try {
      _setError(null);
      final stride = _computeStride(preferences);
      _cachePreferences(preferences, stride);

      // 1. Spawn and initialize background DSP worker isolate
      _isolate = AudioProcessingIsolate();
      _workerErrorSubscription = _isolate!.errorStream.listen((msg) {
        debugPrint('Audio worker error: $msg');
        _failProcessing(msg.error);
      });
      await _isolate!.start(
        sampleRate: sampleRate,
        windowSize: preferences.windowSize,
        windowingFunction: preferences.windowingFunction,
        stride: stride,
        algorithm: preferences.pitchAlgorithm,
        weightingMode: preferences.acousticWeighting,
        smootherOrder: preferences.numMovingAverage,
        numFaultyValues: preferences.pitchHistoryNumFaultyValues,
        includeSpectrum: preferences.scientificMode,
        includeWaveformSnapshot: preferences.scientificMode,
        maxFps: 30,
      );
      _isolate?.configure(
        sensitivity: preferences.sensitivity,
        smootherOrder: preferences.numMovingAverage,
        numFaultyValues: preferences.pitchHistoryNumFaultyValues,
        useMedianFilter: preferences.medianFilter,
        useOctaveJumpGate: preferences.octaveJumpGate,
        mpmCutoffClarity: preferences.mpmCutoffClarity,
        mpmPeakThresholdRatio: preferences.mpmPeakThresholdRatio,
        twmMaxHarmonics: preferences.twmMaxHarmonics,
        twmInharmonicity: preferences.twmInharmonicity,
        twmMaxMismatchError: preferences.twmMaxMismatchError,
        includeSpectrum: preferences.scientificMode,
        includeWaveformSnapshot: preferences.scientificMode,
      );

      // 2. Keep all DSP frames for telemetry and watchdogs; render at UI cadence.
      _resultSubscription = _isolate!.unthrottledResultStream.listen((
        AudioAnalysisResult result,
      ) {
        _lastAnalysisAt = DateTime.now();
        if (!_analysisStreamController.isClosed) {
          _analysisStreamController.add(result);
        }
      });
      _uiResultSubscription = _isolate!.throttledResultStream.listen((result) {
        if (!_uiAnalysisStreamController.isClosed) {
          _uiAnalysisStreamController.add(result);
        }
      });

      // 3. Create Audio Source and attach listeners BEFORE calling start()
      // so initial permission/hardware errors emitted on the broadcast stream are never lost.
      if (forceMock) {
        _audioSource = MockAudioSource(
          sampleRate: sampleRate,
          initialSignal: MockHarmonicSignal(
            fundamentalFrequency: 440.0,
            harmonicAmplitudes: const [1.0, 0.5, 0.25],
            overallAmplitude: 0.8,
          ),
          isRealtime: true,
        );
      } else {
        _audioSource =
            audioSourceFactory?.call(sampleRate) ??
            MicrophoneAudioSource(
              sampleRate: sampleRate,
              removeDcOffset: false,
              permissionService: _permissionService,
            );
      }

      if (_audioSource case final MicrophoneAudioSource micSource) {
        _sampleRateSubscription = micSource.sampleRateStream.listen(
          _applyNegotiatedSampleRate,
        );
      }

      _consecutiveZeroSamples = 0;
      _setHardwareMuted(false);

      _sampleSubscription = _audioSource!.sampleStream.listen(
        (Float32List chunk) {
          _updateSilenceWatchdog(chunk);
          if (_waveWriterDuration > 0) {
            _waveRingBuffer.write(chunk);
          }
          _isolate?.postSamples(chunk);
        },
        onError: (Object error) {
          final sourceError = error is AudioSourceError
              ? error
              : MicrophoneUnavailableError(error.toString());
          _isRunning = false;
          _setError(sourceError);
        },
      );

      _sourceStateSubscription = _audioSource!.stateStream.listen((
        sourceState,
      ) {
        if (sourceState == AudioSourceState.error) {
          _isRunning = false;
          _setError(
            _audioSource?.lastError ??
                const MicrophoneUnavailableError('Microphone hardware error'),
          );
        } else if (sourceState == AudioSourceState.idle && _isRunning) {
          _isRunning = false;
          _setError(
            const MicrophoneUnavailableError(
              'Microphone stream ended unexpectedly',
            ),
          );
        } else if (sourceState == AudioSourceState.recording) {
          _isRunning = true;
          _lastAnalysisAt = DateTime.now();
          _setError(null);
        }
      });

      await _audioSource!.start();
      if (_audioSource != null) {
        _applyNegotiatedSampleRate(_audioSource!.sampleRate);
      }

      if (_audioSource?.state == AudioSourceState.recording) {
        _isRunning = true;
        _startAnalysisWatchdog();
      } else {
        final startupError =
            _lastError ??
            _audioSource?.lastError ??
            const MicrophoneUnavailableError('Failed to start audio source');
        await stop();
        _setError(startupError);
      }
    } catch (e, st) {
      debugPrint('Failed to start audio pipeline coordinator: $e\n$st');
      final startupError = e is AudioSourceError
          ? e
          : MicrophoneUnavailableError(e.toString());
      await stop();
      _setError(startupError);
    } finally {
      _isStarting = false;
    }
  }

  /// Hot-reconfigures the DSP pipeline with only changed preferences.
  void reconfigure(AppPreferences preferences) {
    _waveWriterDuration = preferences.waveWriterDuration;
    if (_waveWriterDuration <= 0) {
      _waveRingBuffer.clear();
    }

    if (_isolate == null || !_isRunning) return;

    final stride = _computeStride(preferences);
    final algorithm = preferences.pitchAlgorithm != _lastAlgorithm
        ? preferences.pitchAlgorithm
        : null;
    final weighting = preferences.acousticWeighting != _lastWeightingMode
        ? preferences.acousticWeighting
        : null;
    final windowSize = preferences.windowSize != _lastWindowSize
        ? preferences.windowSize
        : null;
    final windowingFunction =
        preferences.windowingFunction != _lastWindowingFunction
        ? preferences.windowingFunction
        : null;
    final changedStride = stride != _lastStride ? stride : null;
    final sensitivity = preferences.sensitivity != _lastSensitivity
        ? preferences.sensitivity
        : null;
    final smootherOrder = preferences.numMovingAverage != _lastSmootherOrder
        ? preferences.numMovingAverage
        : null;
    final numFaultyValues =
        preferences.pitchHistoryNumFaultyValues != _lastNumFaultyValues
        ? preferences.pitchHistoryNumFaultyValues
        : null;
    final useMedianFilter = preferences.medianFilter != _lastUseMedianFilter
        ? preferences.medianFilter
        : null;
    final useOctaveJumpGate =
        preferences.octaveJumpGate != _lastUseOctaveJumpGate
        ? preferences.octaveJumpGate
        : null;
    final mpmCutoff = preferences.mpmCutoffClarity != _lastMpmCutoffClarity
        ? preferences.mpmCutoffClarity
        : null;
    final mpmPeakRatio =
        preferences.mpmPeakThresholdRatio != _lastMpmPeakThresholdRatio
        ? preferences.mpmPeakThresholdRatio
        : null;
    final twmMaxHarmonics = preferences.twmMaxHarmonics != _lastTwmMaxHarmonics
        ? preferences.twmMaxHarmonics
        : null;
    final twmInharmonicity =
        preferences.twmInharmonicity != _lastTwmInharmonicity
        ? preferences.twmInharmonicity
        : null;
    final twmMaxMismatch =
        preferences.twmMaxMismatchError != _lastTwmMaxMismatchError
        ? preferences.twmMaxMismatchError
        : null;
    final scientificModeChanged =
        preferences.scientificMode != _lastScientificMode;

    if (algorithm == null &&
        weighting == null &&
        windowSize == null &&
        windowingFunction == null &&
        changedStride == null &&
        sensitivity == null &&
        smootherOrder == null &&
        numFaultyValues == null &&
        useMedianFilter == null &&
        useOctaveJumpGate == null &&
        mpmCutoff == null &&
        mpmPeakRatio == null &&
        twmMaxHarmonics == null &&
        twmInharmonicity == null &&
        twmMaxMismatch == null &&
        !scientificModeChanged) {
      return;
    }

    _cachePreferences(preferences, stride);

    _isolate!.configure(
      algorithm: algorithm,
      weightingMode: weighting,
      windowSize: windowSize,
      windowingFunction: windowingFunction,
      stride: changedStride,
      sensitivity: sensitivity,
      smootherOrder: smootherOrder,
      numFaultyValues: numFaultyValues,
      useMedianFilter: useMedianFilter,
      useOctaveJumpGate: useOctaveJumpGate,
      mpmCutoffClarity: mpmCutoff,
      mpmPeakThresholdRatio: mpmPeakRatio,
      twmMaxHarmonics: twmMaxHarmonics,
      twmInharmonicity: twmInharmonicity,
      twmMaxMismatchError: twmMaxMismatch,
      includeSpectrum: scientificModeChanged
          ? preferences.scientificMode
          : null,
      includeWaveformSnapshot: scientificModeChanged
          ? preferences.scientificMode
          : null,
    );
  }

  /// Converts spectrum amplitudes from an analysis result into [LineCoordinates].
  static LineCoordinates? convertSpectrumToLineCoordinates(
    Float32List? spectrum, {
    int sampleRate = AcousticConstants.defaultSampleRate,
    int windowSize = 2048,
    double? maxFrequency,
  }) {
    if (spectrum == null || spectrum.isEmpty) return null;

    final points = <Offset>[];
    final numBins = spectrum.length;
    final binWidth = sampleRate / windowSize;
    final cutoffFreq = maxFrequency ?? (sampleRate / 2.0);

    // Preserve full spectral bin resolution so multiple sharp harmonic peaks are clearly rendered
    for (var i = 0; i < numBins; i++) {
      final freq = i * binWidth;
      if (freq > cutoffFreq) break;
      points.add(Offset(freq, spectrum[i].clamp(0.0, 1.0)));
    }

    return points.isNotEmpty ? LineCoordinates(points) : null;
  }

  /// Converts autocorrelation results into [LineCoordinates].
  /// Matches Kotlin's `correlationPlotData = correlationPlotData.mutate(times, plotValuesNormalized)`.
  static LineCoordinates? convertCorrelationToLineCoordinates(
    Float32List? values,
    Float32List? times,
  ) {
    if (values == null || times == null || values.isEmpty || times.isEmpty) {
      return null;
    }

    final count = math.min(values.length, times.length);
    final points = <Offset>[];
    // Full sample density for smooth continuous autocorrelation curve without jagged polygonal lines
    for (var i = 0; i < count; i++) {
      points.add(Offset(times[i], values[i]));
    }

    return points.isNotEmpty ? LineCoordinates(points) : null;
  }

  /// Converts time-domain waveform snapshot into [LineCoordinates].
  /// If [displayPoints] is less than or equal to snapshot length, searches for
  /// a rising-edge zero-crossing trigger in the first half of snapshot so the waveform
  /// remains visually stable on screen like an oscilloscope.
  static LineCoordinates? convertWaveformToLineCoordinates(
    Float32List? snapshot, {
    int sampleRate = AcousticConstants.defaultSampleRate,
    int? displayPoints,
  }) {
    if (snapshot == null || snapshot.isEmpty) return null;

    final len = snapshot.length;
    var targetPoints = displayPoints ?? len;
    if (targetPoints > len) {
      targetPoints = len;
    }

    var triggerIndex = 0;
    if (displayPoints != null && displayPoints < len) {
      final maxSearch = (len ~/ 2).clamp(1, len - displayPoints);
      for (var i = 1; i < maxSearch; i++) {
        if (snapshot[i - 1] <= 0.0 && snapshot[i] > 0.0) {
          triggerIndex = i;
          break;
        }
      }
    }

    final points = <Offset>[];
    final available = math.min(targetPoints, len - triggerIndex);
    for (var i = 0; i < available; i++) {
      final sampleIdx = triggerIndex + i;
      final t = i / sampleRate;
      final y = (0.5 + 0.5 * snapshot[sampleIdx]).clamp(0.0, 1.0);
      points.add(Offset(t, y));
    }

    return points.isNotEmpty ? LineCoordinates(points) : null;
  }

  /// Exports the latest [durationSeconds] of audio from the ring buffer as a WAV file.
  Uint8List? exportWavSnapshot({int durationSeconds = 1}) {
    if (durationSeconds <= 0) return null;
    final sampleCount = sampleRate * durationSeconds;
    final samples = _waveRingBuffer.getLatestSnapshot(sampleCount);
    if (samples.isEmpty) return null;

    return WaveWriter.encodeWavBytes(data: samples, sampleRate: sampleRate);
  }

  /// Gracefully stops audio capture and processing.
  Future<void> stop() async {
    _isRunning = false;
    _analysisStallTimer?.cancel();
    _analysisStallTimer = null;
    _lastAnalysisAt = null;
    _consecutiveZeroSamples = 0;
    _setHardwareMuted(false);
    _clearCachedPreferences();

    await _sampleSubscription?.cancel();
    _sampleSubscription = null;

    await _sourceStateSubscription?.cancel();
    _sourceStateSubscription = null;

    await _sampleRateSubscription?.cancel();
    _sampleRateSubscription = null;

    await _resultSubscription?.cancel();
    _resultSubscription = null;
    await _uiResultSubscription?.cancel();
    _uiResultSubscription = null;

    await _workerErrorSubscription?.cancel();
    _workerErrorSubscription = null;

    try {
      await _audioSource?.stop();
      await _audioSource?.dispose();
    } catch (_) {}
    _audioSource = null;

    try {
      await _isolate?.dispose();
    } catch (_) {}
    _isolate = null;
  }

  /// Permanently disposes all resources.
  Future<void> dispose() async {
    await stop();
    await _analysisStreamController.close();
    await _uiAnalysisStreamController.close();
    await _errorStreamController.close();
    await _hardwareMutedController.close();
  }
}
