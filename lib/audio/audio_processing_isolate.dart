import 'dart:async';
import 'dart:collection';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import '../core/constants/acoustic_constants.dart';
import '../domain/models/dsp_enums.dart';
import '../dsp/correlation/auto_correlation.dart';
import '../dsp/correlation/correlation.dart';
import '../dsp/fft/fft.dart';
import '../dsp/fft/power_spectrum.dart';
import '../dsp/pipeline/tuner_dsp_pipeline.dart';
import '../dsp/windowing/windowing.dart';
import 'audio_messages.dart';
import 'audio_ring_buffer.dart';

/// Top-level initialization parameter bundle passed to [Isolate.spawn].
class _IsolateInitParams {
  const _IsolateInitParams({
    required this.toMainSendPort,
    required this.sampleRate,
    required this.windowSize,
    required this.windowingFunction,
    required this.stride,
    required this.algorithm,
    required this.weightingMode,
    required this.smootherOrder,
    required this.numFaultyValues,
    required this.includeWaveformSnapshot,
    required this.snapshotSize,
    required this.includeSpectrum,
  });

  final SendPort toMainSendPort;
  final int sampleRate;
  final int windowSize;
  final WindowingFunction windowingFunction;
  final int stride;
  final PitchAlgorithm algorithm;
  final AcousticWeightingMode weightingMode;
  final int smootherOrder;
  final int numFaultyValues;
  final bool includeWaveformSnapshot;
  final int snapshotSize;
  final bool includeSpectrum;
}

/// Top-level worker isolate entry function executing DSP algorithms in isolation.
void _audioWorkerEntry(_IsolateInitParams initParams) async {
  final fromMainPort = ReceivePort();
  // Handshake step 1: send worker SendPort to main isolate
  initParams.toMainSendPort.send(fromMainPort.sendPort);

  var currentSampleRate = initParams.sampleRate;
  var currentWindowSize = initParams.windowSize;
  var currentWindowingFunction = initParams.windowingFunction;
  var currentStride = initParams.stride;
  var currentAlgorithm = initParams.algorithm;
  var currentWeightingMode = initParams.weightingMode;
  var currentSmootherOrder = initParams.smootherOrder;
  var currentNumFaultyValues = initParams.numFaultyValues;
  int? currentSensitivity;
  bool? currentUseMedianFilter;
  bool? currentUseOctaveJumpGate;
  double? currentMpmCutoffClarity;
  double? currentMpmPeakThresholdRatio;
  int? currentTwmMaxHarmonics;
  double? currentTwmInharmonicity;
  double? currentTwmMaxMismatchError;
  var includeSnapshot = initParams.includeWaveformSnapshot;
  var snapshotSize = initParams.snapshotSize;
  var includeSpectrum = initParams.includeSpectrum;

  // Internal sliding ring buffer for the worker
  var ringBuffer = AudioRingBuffer(
    capacity: math.max(16384, currentWindowSize * 4),
  );

  var pipeline = TunerDspPipeline(
    frameSize: currentWindowSize,
    algorithm: initParams.algorithm,
    weightingMode: initParams.weightingMode,
    windowingFunction: currentWindowingFunction,
    smootherOrder: initParams.smootherOrder,
    numFaultyValues: initParams.numFaultyValues,
  );

  var analysisBuffer = Float32List(currentWindowSize);
  var dcRemovedPlotBuffer = Float32List(currentWindowSize);
  var correlationInstance = Correlation(
    currentWindowSize,
    windowType: currentWindowingFunction,
  );
  var autoCorrData = AutoCorrelationData(
    size: currentWindowSize,
    dt: 1.0 / currentSampleRate,
  );
  FFT? fftInstance;
  Float32List? fftOutBuffer;
  var windowedFftInput = Float32List(currentWindowSize);
  var fftWindow = Windowing.getWindow(
    currentWindowingFunction,
    currentWindowSize,
  );

  // Handshake step 2: worker ready
  initParams.toMainSendPort.send(const WorkerReadyMessage());

  await for (final message in fromMainPort) {
    if (message is AudioDataMessage) {
      try {
        ringBuffer.write(message.samples);

        while (ringBuffer.canReadWindow(currentWindowSize)) {
          final frameStartSample =
              ringBuffer.totalSamplesWritten - ringBuffer.availableSamples;
          final readCount = ringBuffer.read(
            analysisBuffer,
            windowSize: currentWindowSize,
            stride: currentStride,
          );

          if (readCount <= 0) break;

          final result = pipeline.process(
            analysisBuffer,
            sampleRate: currentSampleRate,
            hopSize: currentStride,
            frameStartSample: frameStartSample,
          );

          Float32List? snapshot;
          if (includeSnapshot && snapshotSize > 0) {
            final length = math.min(snapshotSize, currentWindowSize);
            snapshot = Float32List.fromList(
              analysisBuffer.sublist(currentWindowSize - length),
            );
          }

          if (includeSnapshot || includeSpectrum) {
            var sum = 0.0;
            for (var i = 0; i < currentWindowSize; i++) {
              final s = analysisBuffer[i];
              sum += s.isFinite ? s : 0.0;
            }
            final mean = sum / currentWindowSize;
            for (var i = 0; i < currentWindowSize; i++) {
              final s = analysisBuffer[i];
              dcRemovedPlotBuffer[i] = (s.isFinite ? s : 0.0) - mean;
            }
          }

          Float32List? correlationValues;
          Float32List? correlationTimes;
          var correlationZero = 0.5;

          if (includeSnapshot) {
            if (correlationInstance.size != currentWindowSize ||
                correlationInstance.windowType != currentWindowingFunction) {
              correlationInstance = Correlation(
                currentWindowSize,
                windowType: currentWindowingFunction,
              );
              autoCorrData = AutoCorrelationData(
                size: currentWindowSize,
                dt: 1.0 / currentSampleRate,
              );
            }
            correlationInstance.correlateToData(
              dcRemovedPlotBuffer,
              autoCorrData,
              disableWindow: false,
            );
            correlationValues = Float32List.fromList(
              autoCorrData.plotValuesNormalized,
            );
            correlationTimes = Float32List.fromList(autoCorrData.times);
            correlationZero = autoCorrData.plotValuesNormalizedZero;
          }

          Float32List? spectrumAmplitudes;
          if (includeSpectrum) {
            if (fftInstance == null || fftInstance.size != currentWindowSize) {
              fftInstance = FFT(currentWindowSize);
              fftOutBuffer = Float32List(currentWindowSize + 2);
              windowedFftInput = Float32List(currentWindowSize);
              fftWindow = Windowing.getWindow(
                currentWindowingFunction,
                currentWindowSize,
              );
            }
            for (var i = 0; i < currentWindowSize; i++) {
              windowedFftInput[i] = dcRemovedPlotBuffer[i] * fftWindow[i];
            }
            fftInstance.fftReal(windowedFftInput, fftOutBuffer!);
            spectrumAmplitudes = PowerSpectrum.fromRealFft(
              fftOutBuffer,
              fftWindow,
            );
          }

          final analysisResult = AudioAnalysisResult.fromPipelineResult(
            result,
            sampleRate: currentSampleRate,
            waveformSnapshot: snapshot,
            spectrumAmplitudes: spectrumAmplitudes,
            correlationValues: correlationValues,
            correlationTimes: correlationTimes,
            correlationZeroPosition: correlationZero,
            timestampMicros: DateTime.now().microsecondsSinceEpoch,
          );

          initParams.toMainSendPort.send(analysisResult);
        }
      } catch (e, st) {
        initParams.toMainSendPort.send(
          WorkerErrorMessage(e.toString(), st.toString()),
        );
      } finally {
        initParams.toMainSendPort.send(const AudioDataProcessedMessage());
      }
    } else if (message is ConfigureDspMessage) {
      try {
        if (message.algorithm != null &&
            message.algorithm != currentAlgorithm) {
          currentAlgorithm = message.algorithm!;
          pipeline.setAlgorithm(currentAlgorithm);
        }
        if (message.weightingMode != null &&
            message.weightingMode != currentWeightingMode) {
          currentWeightingMode = message.weightingMode!;
          pipeline.setWeightingMode(currentWeightingMode);
        }
        if (message.smootherOrder != null &&
            message.smootherOrder != currentSmootherOrder) {
          currentSmootherOrder = message.smootherOrder!;
          pipeline.setSmootherOrder(currentSmootherOrder);
        }
        if (message.numFaultyValues != null &&
            message.numFaultyValues != currentNumFaultyValues) {
          currentNumFaultyValues = message.numFaultyValues!;
          pipeline.setNumFaultyValues(currentNumFaultyValues);
        }
        if (message.sensitivity != null &&
            message.sensitivity != currentSensitivity) {
          final nextSensitivity = message.sensitivity!;
          currentSensitivity = nextSensitivity;
          pipeline.setSensitivity(nextSensitivity);
        }
        final medianChanged =
            message.useMedianFilter != null &&
            message.useMedianFilter != currentUseMedianFilter;
        final jumpChanged =
            message.useOctaveJumpGate != null &&
            message.useOctaveJumpGate != currentUseOctaveJumpGate;
        if (medianChanged || jumpChanged) {
          if (message.useMedianFilter != null) {
            currentUseMedianFilter = message.useMedianFilter;
          }
          if (message.useOctaveJumpGate != null) {
            currentUseOctaveJumpGate = message.useOctaveJumpGate;
          }
          pipeline.setFilterSwitches(
            useMedianFilter: message.useMedianFilter,
            useOctaveJumpGate: message.useOctaveJumpGate,
          );
        }
        final cutoffChanged =
            message.mpmCutoffClarity != null &&
            message.mpmCutoffClarity != currentMpmCutoffClarity;
        final ratioChanged =
            message.mpmPeakThresholdRatio != null &&
            message.mpmPeakThresholdRatio != currentMpmPeakThresholdRatio;
        if (cutoffChanged || ratioChanged) {
          if (message.mpmCutoffClarity != null) {
            currentMpmCutoffClarity = message.mpmCutoffClarity;
          }
          if (message.mpmPeakThresholdRatio != null) {
            currentMpmPeakThresholdRatio = message.mpmPeakThresholdRatio;
          }
          pipeline.setMpmParameters(
            cutoffClarity: message.mpmCutoffClarity,
            peakThresholdRatio: message.mpmPeakThresholdRatio,
          );
        }
        final maxHChanged =
            message.twmMaxHarmonics != null &&
            message.twmMaxHarmonics != currentTwmMaxHarmonics;
        final inhomChanged =
            message.twmInharmonicity != null &&
            message.twmInharmonicity != currentTwmInharmonicity;
        final mismatchChanged =
            message.twmMaxMismatchError != null &&
            message.twmMaxMismatchError != currentTwmMaxMismatchError;
        if (maxHChanged || inhomChanged || mismatchChanged) {
          if (message.twmMaxHarmonics != null) {
            currentTwmMaxHarmonics = message.twmMaxHarmonics;
          }
          if (message.twmInharmonicity != null) {
            currentTwmInharmonicity = message.twmInharmonicity;
          }
          if (message.twmMaxMismatchError != null) {
            currentTwmMaxMismatchError = message.twmMaxMismatchError;
          }
          pipeline.setTwmParameters(
            maxHarmonics: message.twmMaxHarmonics,
            inharmonicity: message.twmInharmonicity,
            maxMismatchError: message.twmMaxMismatchError,
          );
        }
        var sampleRateChanged = false;
        if (message.sampleRate != null &&
            message.sampleRate! > 0 &&
            message.sampleRate != currentSampleRate) {
          currentSampleRate = message.sampleRate!;
          sampleRateChanged = true;
        }
        final ws = message.windowSize;
        final winFunc = message.windowingFunction;
        if (winFunc != null && winFunc != currentWindowingFunction) {
          currentWindowingFunction = winFunc;
          pipeline.setWindowingFunction(currentWindowingFunction);
          fftWindow = Windowing.getWindow(
            currentWindowingFunction,
            currentWindowSize,
          );
          correlationInstance = Correlation(
            currentWindowSize,
            windowType: currentWindowingFunction,
          );
        }
        if (ws != null && ws > 0 && ws != currentWindowSize) {
          if (ws < 2 || (ws & (ws - 1)) != 0) {
            throw ArgumentError.value(
              ws,
              'windowSize',
              'Window size must be a power of two >= 2',
            );
          }
          currentWindowSize = ws;
          pipeline.setFrameSize(currentWindowSize);
          analysisBuffer = Float32List(currentWindowSize);
          dcRemovedPlotBuffer = Float32List(currentWindowSize);
          ringBuffer = AudioRingBuffer(
            capacity: math.max(16384, currentWindowSize * 4),
          );
          fftInstance = null;
          fftOutBuffer = null;
          windowedFftInput = Float32List(currentWindowSize);
          fftWindow = Windowing.getWindow(
            currentWindowingFunction,
            currentWindowSize,
          );
          correlationInstance = Correlation(
            currentWindowSize,
            windowType: currentWindowingFunction,
          );
          autoCorrData = AutoCorrelationData(
            size: currentWindowSize,
            dt: 1.0 / currentSampleRate,
          );
        } else if (sampleRateChanged) {
          ringBuffer.clear();
          pipeline.reset();
          autoCorrData = AutoCorrelationData(
            size: currentWindowSize,
            dt: 1.0 / currentSampleRate,
          );
        }
        if (message.stride != null && message.stride! > 0) {
          currentStride = message.stride!;
        }
        if (message.includeWaveformSnapshot != null) {
          includeSnapshot = message.includeWaveformSnapshot!;
        }
        if (message.snapshotSize != null && message.snapshotSize! > 0) {
          snapshotSize = message.snapshotSize!;
        }
        if (message.includeSpectrum != null) {
          includeSpectrum = message.includeSpectrum!;
        }
      } catch (e, st) {
        initParams.toMainSendPort.send(
          WorkerErrorMessage(e.toString(), st.toString()),
        );
      }
    } else if (message is ResetDspMessage) {
      ringBuffer.clear();
      pipeline.reset();
    } else if (message is DisposeWorkerMessage) {
      fromMainPort.close();
      break;
    }
  }
}

/// Controller managing a dedicated background Dart [Isolate] for offloading
/// intensive audio DSP analysis, with built-in throttled event distribution for UI.
class AudioProcessingIsolate {
  AudioProcessingIsolate();

  Isolate? _isolate;
  ReceivePort? _fromWorkerPort;
  ReceivePort? _errorPort;
  ReceivePort? _exitPort;
  SendPort? _toWorkerPort;
  StreamSubscription? _workerSubscription;
  StreamSubscription? _errorSubscription;
  StreamSubscription? _exitSubscription;
  Completer<void>? _readyCompleter;

  final StreamController<AudioAnalysisResult> _unthrottledController =
      StreamController<AudioAnalysisResult>.broadcast();
  final StreamController<AudioAnalysisResult> _throttledController =
      StreamController<AudioAnalysisResult>.broadcast();
  final StreamController<WorkerErrorMessage> _errorController =
      StreamController<WorkerErrorMessage>.broadcast();

  bool _isInitialized = false;
  bool _isStarting = false;
  bool _isDisposed = false;
  final Queue<Float32List> _pendingAudio = Queue<Float32List>();
  bool _audioInFlight = false;
  int _pendingSampleCount = 0;
  int _droppedSampleCount = 0;
  int _maxPendingSamples = AcousticConstants.defaultSampleRate * 3;

  int get pendingSampleCount => _pendingSampleCount;
  int get droppedSampleCount => _droppedSampleCount;

  int _throttleIntervalMicros = 0;
  int _lastEmitTimestampMicros = 0;
  bool? _lastThrottledIsSilence;
  final Stopwatch _throttleStopwatch = Stopwatch()..start();

  /// Whether the background worker isolate is successfully initialized and active.
  bool get isInitialized => _isInitialized;

  /// Whether this controller has been disposed.
  bool get isDisposed => _isDisposed;

  /// Unthrottled stream of every single audio analysis frame produced by the worker isolate.
  Stream<AudioAnalysisResult> get unthrottledResultStream =>
      _unthrottledController.stream;

  /// Rate-limited / throttled stream tailored for UI rendering (e.g. 30~60 FPS).
  Stream<AudioAnalysisResult> get throttledResultStream =>
      _throttledController.stream;

  /// Stream of diagnostic or unhandled errors emitted by the worker isolate.
  Stream<WorkerErrorMessage> get errorStream => _errorController.stream;

  /// Spawns and initializes the background DSP worker isolate.
  Future<void> start({
    int sampleRate = AcousticConstants.defaultSampleRate,
    int windowSize = 2048,
    WindowingFunction windowingFunction = WindowingFunction.hanning,
    int stride = 512,
    PitchAlgorithm algorithm = PitchAlgorithm.mpm,
    AcousticWeightingMode weightingMode = AcousticWeightingMode.none,
    int smootherOrder = 3,
    int numFaultyValues = 3,
    bool includeWaveformSnapshot = true,
    int snapshotSize = 1024,
    bool includeSpectrum = false,
    int? maxFps = 60,
  }) async {
    if (_isDisposed) {
      throw StateError('Cannot start a disposed AudioProcessingIsolate');
    }
    if (_isInitialized) return;
    if (_isStarting && _readyCompleter != null) {
      return _readyCompleter!.future;
    }

    _isStarting = true;
    _maxPendingSamples = sampleRate * 3;
    _pendingAudio.clear();
    _pendingSampleCount = 0;
    _droppedSampleCount = 0;
    _audioInFlight = false;
    _lastEmitTimestampMicros = 0;
    _lastThrottledIsSilence = null;
    setThrottleFps(maxFps);

    final fromWorkerPort = ReceivePort();
    final errorPort = ReceivePort();
    final exitPort = ReceivePort();
    _fromWorkerPort = fromWorkerPort;
    _errorPort = errorPort;
    _exitPort = exitPort;
    final workerReadyCompleter = Completer<void>();
    _readyCompleter = workerReadyCompleter;

    _errorSubscription = errorPort.listen((dynamic errData) {
      final msg = WorkerErrorMessage(errData.toString());
      if (!_errorController.isClosed) {
        _errorController.add(msg);
      }
      if (!workerReadyCompleter.isCompleted) {
        workerReadyCompleter.completeError(StateError(msg.error));
      }
    });
    _exitSubscription = exitPort.listen((_) {
      if (!workerReadyCompleter.isCompleted && !_isDisposed) {
        workerReadyCompleter.completeError(
          StateError('Audio worker isolate exited before completing handshake'),
        );
      } else if (!_isDisposed && !_errorController.isClosed) {
        _isInitialized = false;
        _errorController.add(
          const WorkerErrorMessage('Audio analysis worker exited unexpectedly'),
        );
      }
    });

    try {
      final initParams = _IsolateInitParams(
        toMainSendPort: fromWorkerPort.sendPort,
        sampleRate: sampleRate,
        windowSize: windowSize,
        windowingFunction: windowingFunction,
        stride: stride,
        algorithm: algorithm,
        weightingMode: weightingMode,
        smootherOrder: smootherOrder,
        numFaultyValues: numFaultyValues,
        includeWaveformSnapshot: includeWaveformSnapshot,
        snapshotSize: snapshotSize,
        includeSpectrum: includeSpectrum,
      );

      final workerIsolate = await Isolate.spawn<_IsolateInitParams>(
        _audioWorkerEntry,
        initParams,
        onError: errorPort.sendPort,
        onExit: exitPort.sendPort,
        debugName: 'AudioProcessingWorkerIsolate',
      );

      if (_isDisposed) {
        workerIsolate.kill(priority: Isolate.immediate);
        if (!workerReadyCompleter.isCompleted) {
          workerReadyCompleter.complete();
        }
        return;
      }
      _isolate = workerIsolate;

      _workerSubscription = fromWorkerPort.listen((message) {
        if (message is SendPort) {
          _toWorkerPort = message;
        } else if (message is WorkerReadyMessage) {
          if (!workerReadyCompleter.isCompleted) {
            workerReadyCompleter.complete();
          }
        } else if (message is AudioAnalysisResult) {
          _dispatchResult(message);
        } else if (message is AudioDataProcessedMessage) {
          _audioInFlight = false;
          _sendNextAudioChunk();
        } else if (message is WorkerErrorMessage) {
          if (!_errorController.isClosed) {
            _errorController.add(message);
          }
        }
      });

      await workerReadyCompleter.future;
      if (!_isDisposed) {
        _isInitialized = true;
      }
    } finally {
      _isStarting = false;
      if (_readyCompleter == workerReadyCompleter) {
        _readyCompleter = null;
      }
    }
  }

  /// Sets the maximum UI frame rate cap in frames per second.
  ///
  /// Passing `null` or `<= 0` disables throttling, causing [throttledResultStream]
  /// to mirror [unthrottledResultStream].
  void setThrottleFps(int? maxFps) {
    if (maxFps != null && maxFps > 0) {
      _throttleIntervalMicros = (1000000 / maxFps).round();
    } else {
      _throttleIntervalMicros = 0;
    }
  }

  void _dispatchResult(AudioAnalysisResult result) {
    if (!_unthrottledController.isClosed) {
      _unthrottledController.add(result);
    }

    if (_throttleIntervalMicros <= 0) {
      if (!_throttledController.isClosed) {
        _throttledController.add(result);
      }
      return;
    }

    final nowMicros = _throttleStopwatch.elapsedMicroseconds;
    final transitionChanged =
        _lastThrottledIsSilence == null ||
        _lastThrottledIsSilence != result.isSilence;
    if (transitionChanged ||
        nowMicros - _lastEmitTimestampMicros >= _throttleIntervalMicros) {
      _lastEmitTimestampMicros = nowMicros;
      _lastThrottledIsSilence = result.isSilence;
      if (!_throttledController.isClosed) {
        _throttledController.add(result);
      }
    }
  }

  /// Sends a chunk of PCM audio samples to the background worker isolate.
  void postSamples(Float32List samples) {
    if (!_isInitialized || _isDisposed || samples.isEmpty) return;
    if (samples.length > _maxPendingSamples) {
      final discarded = samples.length - _maxPendingSamples;
      _droppedSampleCount += discarded;
      samples = Float32List.fromList(samples.sublist(discarded));
    }
    if (!_audioInFlight && _pendingAudio.isEmpty) {
      _audioInFlight = true;
      _toWorkerPort?.send(AudioDataMessage(samples));
      return;
    }
    _pendingAudio.addLast(samples);
    _pendingSampleCount += samples.length;
    while (_pendingSampleCount > _maxPendingSamples &&
        _pendingAudio.length > 1) {
      final discarded = _pendingAudio.removeFirst();
      _pendingSampleCount -= discarded.length;
      _droppedSampleCount += discarded.length;
    }
  }

  void _sendNextAudioChunk() {
    if (_pendingAudio.isEmpty || _isDisposed || !_isInitialized) return;
    final next = _pendingAudio.removeFirst();
    _pendingSampleCount -= next.length;
    _audioInFlight = true;
    _toWorkerPort?.send(AudioDataMessage(next));
  }

  /// Drops queued PCM when a new device or sample rate starts a fresh segment.
  void clearPendingSamples() {
    for (final chunk in _pendingAudio) {
      _droppedSampleCount += chunk.length;
    }
    _pendingAudio.clear();
    _pendingSampleCount = 0;
  }

  /// Updates DSP analysis and engine parameters on the background worker isolate.
  void configure({
    PitchAlgorithm? algorithm,
    AcousticWeightingMode? weightingMode,
    int? windowSize,
    WindowingFunction? windowingFunction,
    int? stride,
    int? sampleRate,
    int? smootherOrder,
    int? numFaultyValues,
    int? sensitivity,
    bool? useMedianFilter,
    bool? useOctaveJumpGate,
    double? mpmCutoffClarity,
    double? mpmPeakThresholdRatio,
    int? twmMaxHarmonics,
    double? twmInharmonicity,
    double? twmMaxMismatchError,
    bool? includeWaveformSnapshot,
    int? snapshotSize,
    bool? includeSpectrum,
  }) {
    if (!_isInitialized || _isDisposed) return;
    if (sampleRate != null && sampleRate > 0) {
      clearPendingSamples();
      _maxPendingSamples = sampleRate * 3;
    }
    _toWorkerPort?.send(
      ConfigureDspMessage(
        algorithm: algorithm,
        weightingMode: weightingMode,
        windowSize: windowSize,
        windowingFunction: windowingFunction,
        stride: stride,
        sampleRate: sampleRate,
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
        includeWaveformSnapshot: includeWaveformSnapshot,
        snapshotSize: snapshotSize,
        includeSpectrum: includeSpectrum,
      ),
    );
  }

  /// Resets internal sliding window buffers and temporal filters on the worker isolate.
  void reset() {
    if (!_isInitialized || _isDisposed) return;
    clearPendingSamples();
    _toWorkerPort?.send(const ResetDspMessage());
  }

  /// Gracefully terminates the background isolate and releases all ports and controllers.
  Future<void> dispose() async {
    if (_isDisposed) return;
    _isDisposed = true;
    _isInitialized = false;
    clearPendingSamples();

    if (_readyCompleter != null && !_readyCompleter!.isCompleted) {
      _readyCompleter!.complete();
    }

    try {
      _toWorkerPort?.send(const DisposeWorkerMessage());
    } catch (_) {}

    await _workerSubscription?.cancel();
    _workerSubscription = null;
    await _errorSubscription?.cancel();
    _errorSubscription = null;
    await _exitSubscription?.cancel();
    _exitSubscription = null;

    _fromWorkerPort?.close();
    _fromWorkerPort = null;
    _errorPort?.close();
    _errorPort = null;
    _exitPort?.close();
    _exitPort = null;

    _isolate?.kill(priority: Isolate.immediate);
    _isolate = null;

    await _unthrottledController.close();
    await _throttledController.close();
    await _errorController.close();
  }
}
