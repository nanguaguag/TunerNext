import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:record/record.dart';

import '../core/constants/acoustic_constants.dart';
import 'audio_source_interface.dart';

/// Abstraction over platform permission status and OS settings navigation.
abstract class PermissionService {
  Future<bool> isMicrophonePermanentlyDenied();
  Future<bool> openAppSettings();
}

/// Default [PermissionService] backed by `permission_handler`.
class PluginPermissionService implements PermissionService {
  const PluginPermissionService();

  @override
  Future<bool> isMicrophonePermanentlyDenied() async {
    try {
      return await ph.Permission.microphone.isPermanentlyDenied;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> openAppSettings() async {
    try {
      return await ph.openAppSettings();
    } catch (_) {
      return false;
    }
  }
}

/// Converts raw 16-bit signed PCM little-endian byte chunks to normalized `Float32List` samples in `[-1.0, 1.0]`.
///
/// Defensively handles unaligned byte offsets and uneven buffer lengths.
/// When [removeDcOffset] is `true`, subtracts the chunk mean before clamping.
Float32List pcm16BytesToFloat32(
  Uint8List chunk, {
  bool removeDcOffset = false,
}) {
  final sampleCount = chunk.lengthInBytes ~/ 2;
  if (sampleCount <= 0) return Float32List(0);

  final floatList = Float32List(sampleCount);
  const normFactor = 1.0 / 32768.0;

  if (chunk.offsetInBytes % 2 == 0) {
    final int16List = chunk.buffer.asInt16List(
      chunk.offsetInBytes,
      sampleCount,
    );
    for (var i = 0; i < sampleCount; i++) {
      floatList[i] = (int16List[i] * normFactor).clamp(-1.0, 1.0);
    }
  } else {
    final byteData = ByteData.sublistView(chunk);
    for (var i = 0; i < sampleCount; i++) {
      final sampleInt16 = byteData.getInt16(i * 2, Endian.little);
      floatList[i] = (sampleInt16 * normFactor).clamp(-1.0, 1.0);
    }
  }

  if (removeDcOffset && sampleCount > 0) {
    var sum = 0.0;
    for (var i = 0; i < sampleCount; i++) {
      sum += floatList[i];
    }
    final mean = sum / sampleCount;
    if (mean.abs() > 1e-7) {
      for (var i = 0; i < sampleCount; i++) {
        floatList[i] = (floatList[i] - mean).clamp(-1.0, 1.0);
      }
    }
  }

  return floatList;
}

/// Abstract platform driver decoupling microphone hardware plugins from business logic.
abstract class MicrophoneDriver {
  /// Checks whether microphone recording permission has been granted.
  Future<bool> hasPermission();

  /// Starts streaming 16-bit mono PCM bytes from the microphone at [sampleRate].
  Future<Stream<Uint8List>> startStream(int sampleRate);

  /// Pauses the audio capture hardware.
  Future<void> pause();

  /// Resumes the audio capture hardware from a paused state.
  Future<void> resume();

  /// Stops streaming and releases active audio capture session.
  Future<void> stop();

  /// Permanently disposes native recording resources.
  Future<void> dispose();
}

/// Optional capability for drivers that can enumerate audio input devices for hot-plug detection.
abstract interface class InputDeviceListingDriver {
  Future<List<String>> listInputDeviceIds();
}

/// Production implementation of [MicrophoneDriver] powered by the cross-platform `record` plugin.
class RecordPluginMicrophoneDriver
    implements MicrophoneDriver, InputDeviceListingDriver {
  RecordPluginMicrophoneDriver({
    AudioRecorder? recorder,
    this.platformOverride,
    this.startStreamOverride,
  }) {
    _recorder = recorder;
  }

  AudioRecorder? _recorder;
  final TargetPlatform? platformOverride;
  final Future<Stream<Uint8List>> Function(RecordConfig config)?
  startStreamOverride;
  bool _stoppedOnPause = false;

  AudioRecorder get _activeRecorder => _recorder ??= AudioRecorder();

  /// Ordered Android audio sources: prefer [AndroidAudioSource.unprocessed]
  /// to bypass vendor HAL steady-tone/whistle suppression and AGC, falling
  /// back cleanly on devices that do not support unprocessed capture.
  static const List<AndroidAudioSource> androidAudioSourcePreference = [
    AndroidAudioSource.unprocessed,
    AndroidAudioSource.mic,
    AndroidAudioSource.defaultSource,
  ];

  RecordConfig _buildRecordConfig(
    int sampleRate, {
    AndroidAudioSource? androidAudioSource,
  }) {
    return RecordConfig(
      encoder: AudioEncoder.pcm16bits,
      sampleRate: sampleRate,
      numChannels: 1,
      // Crucial acoustic tuning settings: disable voice processing algorithms
      // so musical overtone resonances are not attenuated or classified as ambient noise.
      autoGain: false,
      echoCancel: false,
      noiseSuppress: false,
      androidConfig: androidAudioSource != null
          ? AndroidRecordConfig(audioSource: androidAudioSource)
          : const AndroidRecordConfig(),
    );
  }

  Future<Stream<Uint8List>> _invokeStartStream(RecordConfig config) {
    final override = startStreamOverride;
    if (override != null) return override(config);
    return _activeRecorder.startStream(config);
  }

  @override
  Future<bool> hasPermission() => _activeRecorder.hasPermission();

  @override
  Future<Stream<Uint8List>> startStream(int sampleRate) async {
    _stoppedOnPause = false;
    final platform = platformOverride ?? defaultTargetPlatform;
    if (!kIsWeb && platform == TargetPlatform.android) {
      Object? lastError;
      for (final source in androidAudioSourcePreference) {
        try {
          return await _invokeStartStream(
            _buildRecordConfig(sampleRate, androidAudioSource: source),
          );
        } catch (error) {
          lastError = error;
          if (startStreamOverride == null) {
            try {
              await _recorder?.stop();
            } catch (_) {}
          }
        }
      }
      throw lastError ?? StateError('Failed to open Android microphone stream');
    }
    return _invokeStartStream(_buildRecordConfig(sampleRate));
  }

  @override
  Future<void> pause() async {
    // Stopping releases native Android AudioRecord / iOS AVAudioSession so hardware
    // privacy indicators turn off and battery is conserved in background.
    _stoppedOnPause = true;
    await _recorder?.stop();
  }

  @override
  Future<void> resume() {
    if (_stoppedOnPause) {
      return Future<void>.error(
        StateError(
          'Recorder hardware was stopped on pause; stream restart required',
        ),
      );
    }
    return _activeRecorder.resume();
  }

  @override
  Future<void> stop() async {
    _stoppedOnPause = false;
    try {
      await _recorder?.stop();
    } catch (_) {}
  }

  @override
  Future<void> dispose() async {
    _stoppedOnPause = false;
    try {
      await _recorder?.dispose();
    } catch (_) {}
  }

  @override
  Future<List<String>> listInputDeviceIds() async {
    try {
      final devices = await _activeRecorder.listInputDevices();
      return devices.map((d) => d.id).toList();
    } catch (_) {
      return const [];
    }
  }
}

/// Real-time platform microphone audio source implementing [AudioSource].
///
/// Features:
/// - 16-bit PCM streaming converted to normalized `Float32List` single-channel frames.
/// - Automatic app lifecycle management via [WidgetsBindingObserver] (suspends recording
///   in background to extinguish privacy indicators and save battery; resumes on foreground).
/// - Dynamic permission check and structured error propagation.
/// - Injectable [MicrophoneDriver] for deterministic unit and integration testing.
class MicrophoneAudioSource with WidgetsBindingObserver implements AudioSource {
  static const EventChannel _androidAudioRouteChannel = EventChannel(
    'de.moekadu.tuner/audio_route',
  );

  MicrophoneAudioSource({
    MicrophoneDriver? driver,
    int sampleRate = AcousticConstants.defaultSampleRate,
    this.fallbackSampleRates = const [48000, 44100, 22050],
    this.channelCount = 1,
    this.handleLifecycleEvents = true,
    this.platformOverride,
    this.removeDcOffset = false,
    PermissionService? permissionService,
    Stream<void>? deviceChangeStream,
  }) : _driver = driver ?? RecordPluginMicrophoneDriver(),
       _preferredSampleRate = sampleRate,
       _negotiatedSampleRate = sampleRate,
       _permissionService =
           permissionService ?? const PluginPermissionService(),
       _externalDeviceChangeStream = deviceChangeStream,
       assert(sampleRate > 0, 'Sample rate must be positive'),
       assert(channelCount == 1, 'Only mono audio is currently supported') {
    if (handleLifecycleEvents) {
      WidgetsBinding.instance.addObserver(this);
    }
    _attachDeviceChangeMonitors();
  }

  final MicrophoneDriver _driver;
  final int _preferredSampleRate;
  int _negotiatedSampleRate;
  bool _hasOpenedStream = false;

  /// Fallback sample rates tried in order if the preferred rate fails to open.
  final List<int> fallbackSampleRates;

  @override
  int get sampleRate => _negotiatedSampleRate;

  @override
  final int channelCount;

  /// Whether this source automatically attaches to [WidgetsBinding] lifecycle changes.
  final bool handleLifecycleEvents;

  /// Optional platform override used in unit tests to verify desktop vs mobile lifecycle rules.
  final TargetPlatform? platformOverride;

  /// Whether incoming 16-bit PCM chunks remove per-chunk DC bias upon conversion.
  final bool removeDcOffset;

  final PermissionService _permissionService;
  final Stream<void>? _externalDeviceChangeStream;

  final StreamController<Float32List> _sampleController =
      StreamController<Float32List>.broadcast();
  final StreamController<AudioSourceState> _stateController =
      StreamController<AudioSourceState>.broadcast();
  final StreamController<int> _sampleRateController =
      StreamController<int>.broadcast();

  AudioSourceState _state = AudioSourceState.idle;
  AudioSourceError? _lastError;
  StreamSubscription<Uint8List>? _streamSubscription;
  StreamSubscription<dynamic>? _deviceChangeSubscription;
  Timer? _devicePollTimer;
  List<String>? _lastDeviceIds;
  bool _wasRecordingBeforeSleep = false;
  bool _isDisposed = false;
  bool _isStarting = false;
  bool _isRestartingForRoute = false;
  int? _leftoverByte;

  @override
  Stream<Float32List> get sampleStream => _sampleController.stream;

  @override
  Stream<AudioSourceState> get stateStream => _stateController.stream;

  /// Emits whenever sample rate negotiation changes the active stream rate.
  Stream<int> get sampleRateStream => _sampleRateController.stream;

  @override
  AudioSourceState get state => _state;

  @override
  AudioSourceError? get lastError => _lastError;

  void _attachDeviceChangeMonitors() {
    if (_externalDeviceChangeStream != null) {
      _deviceChangeSubscription = _externalDeviceChangeStream.listen((_) {
        unawaited(restartForDeviceChange());
      });
      return;
    }

    if (!handleLifecycleEvents) return;

    final platform = platformOverride ?? defaultTargetPlatform;
    if (platform == TargetPlatform.android) {
      try {
        _deviceChangeSubscription = _androidAudioRouteChannel
            .receiveBroadcastStream()
            .listen((_) {
              unawaited(restartForDeviceChange());
            }, onError: (Object _) {});
      } catch (_) {}
    } else if (_driver is InputDeviceListingDriver) {
      _devicePollTimer = Timer.periodic(
        const Duration(milliseconds: 2500),
        (_) => _pollInputDevices(),
      );
    }
  }

  Future<void> _pollInputDevices() async {
    if (_isDisposed || _state != AudioSourceState.recording) return;
    final driver = _driver;
    if (driver is InputDeviceListingDriver) {
      try {
        final ids = await (driver as InputDeviceListingDriver)
            .listInputDeviceIds();
        if (_isDisposed || _state != AudioSourceState.recording) return;
        final previous = _lastDeviceIds;
        _lastDeviceIds = ids;
        if (previous != null && !_listEquals(previous, ids)) {
          await restartForDeviceChange();
        }
      } catch (_) {}
    }
  }

  static bool _listEquals(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  /// Restarts the active microphone stream smoothly after an audio peripheral hot-plug.
  Future<void> restartForDeviceChange() async {
    if (_isDisposed ||
        _isRestartingForRoute ||
        _isStarting ||
        _state != AudioSourceState.recording) {
      return;
    }
    _isRestartingForRoute = true;
    try {
      await _streamSubscription?.cancel();
      _streamSubscription = null;
      _leftoverByte = null;
      try {
        await _driver.stop();
      } catch (_) {}
      if (!_isDisposed) {
        await _openAndListenStream();
      }
    } catch (e) {
      if (!_isDisposed) {
        final sourceError = MicrophoneUnavailableError(e.toString());
        _lastError = sourceError;
        _changeState(AudioSourceState.error);
        if (!_sampleController.isClosed) {
          _sampleController.addError(sourceError);
        }
      }
    } finally {
      _isRestartingForRoute = false;
    }
  }

  List<int> _candidateSampleRates() {
    final candidates = <int>[_preferredSampleRate];
    for (final rate in fallbackSampleRates) {
      if (rate > 0 && !candidates.contains(rate)) {
        candidates.add(rate);
      }
    }
    return candidates;
  }

  void _changeState(AudioSourceState newState) {
    if (_state != newState) {
      _state = newState;
      if (!_stateController.isClosed) {
        _stateController.add(newState);
      }
    }
  }

  void _checkNotDisposed() {
    if (_isDisposed) {
      throw const AudioSourceClosedError(
        'MicrophoneAudioSource is already disposed',
      );
    }
  }

  @override
  Future<void> start() async {
    _checkNotDisposed();
    if (_state == AudioSourceState.recording || _isStarting) return;

    _isStarting = true;
    try {
      final hasPermission = await _driver.hasPermission();
      if (_isDisposed) return;

      if (!hasPermission) {
        final isPermanentlyDenied = await _permissionService
            .isMicrophonePermanentlyDenied();
        if (_isDisposed) return;
        final error = PermissionDeniedError(
          isPermanentlyDenied: isPermanentlyDenied,
        );
        _lastError = error;
        _changeState(AudioSourceState.error);
        if (!_sampleController.isClosed) {
          _sampleController.addError(error);
        }
        return;
      }

      await _openAndListenStream();
    } catch (e) {
      if (_isDisposed) return;
      final sourceError = MicrophoneUnavailableError(e.toString());
      _lastError = sourceError;
      _changeState(AudioSourceState.error);
      if (!_sampleController.isClosed) {
        _sampleController.addError(sourceError);
      }
    } finally {
      _isStarting = false;
    }
  }

  Future<void> _openAndListenStream() async {
    await _streamSubscription?.cancel();
    _streamSubscription = null;
    if (_isDisposed) return;

    Stream<Uint8List>? byteStream;
    Object? lastStreamError;
    var negotiatedRate = _preferredSampleRate;
    for (final rate in _candidateSampleRates()) {
      try {
        byteStream = await _driver.startStream(rate);
        negotiatedRate = rate;
        break;
      } catch (e) {
        lastStreamError = e;
      }
    }
    if (byteStream == null) {
      throw lastStreamError ??
          StateError('Failed to start microphone stream at any sample rate');
    }

    if (_negotiatedSampleRate != negotiatedRate || _hasOpenedStream) {
      _negotiatedSampleRate = negotiatedRate;
      if (!_sampleRateController.isClosed) {
        _sampleRateController.add(negotiatedRate);
      }
    }
    _hasOpenedStream = true;

    if (_driver case final InputDeviceListingDriver lister) {
      try {
        _lastDeviceIds = await lister.listInputDeviceIds();
      } catch (_) {}
    }

    if (_isDisposed) {
      try {
        await _driver.stop();
      } catch (_) {}
      return;
    }

    _lastError = null;
    _leftoverByte = null;
    _changeState(AudioSourceState.recording);

    _streamSubscription = byteStream.listen(
      (chunk) {
        Uint8List alignedChunk;
        if (_leftoverByte != null) {
          alignedChunk = Uint8List(chunk.length + 1);
          alignedChunk[0] = _leftoverByte!;
          alignedChunk.setRange(1, alignedChunk.length, chunk);
          _leftoverByte = null;
        } else {
          alignedChunk = chunk;
        }

        if (alignedChunk.length % 2 != 0) {
          _leftoverByte = alignedChunk.last;
          alignedChunk = Uint8List.sublistView(
            alignedChunk,
            0,
            alignedChunk.length - 1,
          );
        }

        final floatSamples = pcm16BytesToFloat32(
          alignedChunk,
          removeDcOffset: removeDcOffset,
        );
        if (floatSamples.isNotEmpty && !_sampleController.isClosed) {
          _sampleController.add(floatSamples);
        }
      },
      onError: (Object error) {
        if (_isDisposed) return;
        final sourceError = MicrophoneUnavailableError(error.toString());
        _lastError = sourceError;
        _changeState(AudioSourceState.error);
        if (!_sampleController.isClosed) {
          _sampleController.addError(sourceError);
        }
      },
      onDone: () {
        if (!_isDisposed &&
            !_isRestartingForRoute &&
            _state == AudioSourceState.recording) {
          _changeState(AudioSourceState.idle);
        }
      },
      cancelOnError: false,
    );
  }

  @override
  Future<void> pause() async {
    _checkNotDisposed();
    if (_state != AudioSourceState.recording) return;

    _leftoverByte = null;
    _changeState(AudioSourceState.paused);
    try {
      await _driver.pause();
    } catch (_) {}
  }

  @override
  Future<void> resume() async {
    _checkNotDisposed();
    if (_state == AudioSourceState.recording) return;

    if (_state == AudioSourceState.paused) {
      try {
        await _driver.resume();
        if (_isDisposed) return;
        _leftoverByte = null;
        _changeState(AudioSourceState.recording);
      } catch (_) {
        if (_isDisposed) return;
        await _streamSubscription?.cancel();
        _streamSubscription = null;
        _leftoverByte = null;
        _changeState(AudioSourceState.idle);
        await start();
      }
    } else {
      await start();
    }
  }

  @override
  Future<void> stop() async {
    _checkNotDisposed();
    if (_state == AudioSourceState.idle) return;

    _leftoverByte = null;
    _changeState(AudioSourceState.idle);

    await _streamSubscription?.cancel();
    _streamSubscription = null;

    try {
      await _driver.stop();
    } catch (_) {}
  }

  @override
  Future<void> dispose() async {
    if (_isDisposed) return;
    _isDisposed = true;
    _leftoverByte = null;
    _changeState(AudioSourceState.disposed);

    if (handleLifecycleEvents) {
      try {
        WidgetsBinding.instance.removeObserver(this);
      } catch (_) {}
    }

    await _streamSubscription?.cancel();
    _streamSubscription = null;
    await _deviceChangeSubscription?.cancel();
    _deviceChangeSubscription = null;
    _devicePollTimer?.cancel();
    _devicePollTimer = null;

    try {
      await _driver.stop();
      await _driver.dispose();
    } catch (_) {}

    await _sampleController.close();
    await _stateController.close();
    await _sampleRateController.close();
  }

  /// Handles AppLifecycleState transitions to preserve privacy and battery.
  @override
  void didChangeAppLifecycleState(AppLifecycleState lifecycleState) {
    handleAppLifecycleChange(lifecycleState);
  }

  /// Explicitly processes app lifecycle changes (callable during testing without binding).
  Future<void> handleAppLifecycleChange(
    AppLifecycleState lifecycleState,
  ) async {
    if (_isDisposed) return;

    final platform = platformOverride ?? defaultTargetPlatform;
    final isDesktop =
        platform == TargetPlatform.macOS ||
        platform == TargetPlatform.windows ||
        platform == TargetPlatform.linux;

    switch (lifecycleState) {
      case AppLifecycleState.inactive:
        // On desktop platforms, `inactive` fires on window focus loss (e.g. reading sheet music).
        if (!isDesktop && _state == AudioSourceState.recording) {
          _wasRecordingBeforeSleep = true;
          await pause();
        }
        break;
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        if (_state == AudioSourceState.recording) {
          _wasRecordingBeforeSleep = true;
          await pause();
        }
        break;
      case AppLifecycleState.resumed:
        if (_wasRecordingBeforeSleep) {
          _wasRecordingBeforeSleep = false;
          await resume();
        }
        break;
      case AppLifecycleState.detached:
        await dispose();
        break;
    }
  }
}
