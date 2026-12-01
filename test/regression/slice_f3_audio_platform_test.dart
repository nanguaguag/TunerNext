import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tuner_flutter/audio/audio_pipeline_coordinator.dart';
import 'package:tuner_flutter/audio/audio_source_interface.dart';
import 'package:tuner_flutter/audio/microphone_audio_source.dart';
import 'package:tuner_flutter/data/preferences/app_preferences.dart';
import 'package:tuner_flutter/ui/common/audio_error_banner.dart';
import 'package:tuner_flutter/ui/screens/instrument_tuner_screen.dart';

class _NegotiatingFakeDriver implements MicrophoneDriver {
  _NegotiatingFakeDriver({
    this.hasPerm = true,
    this.supportedRates = const {48000, 22050},
  });

  final bool hasPerm;
  final Set<int> supportedRates;
  final List<int> attemptedRates = [];
  StreamController<Uint8List> streamController =
      StreamController<Uint8List>.broadcast();
  int stopCount = 0;

  @override
  Future<bool> hasPermission() async => hasPerm;

  @override
  Future<Stream<Uint8List>> startStream(int sampleRate) async {
    attemptedRates.add(sampleRate);
    if (!supportedRates.contains(sampleRate)) {
      throw StateError('Unsupported sample rate $sampleRate');
    }
    if (streamController.isClosed) {
      streamController = StreamController<Uint8List>.broadcast();
    }
    return streamController.stream;
  }

  @override
  Future<void> pause() async {}

  @override
  Future<void> resume() async {}

  @override
  Future<void> stop() async {
    stopCount++;
  }

  @override
  Future<void> dispose() async {
    await streamController.close();
  }
}

class _FakePermissionService implements PermissionService {
  _FakePermissionService({this.permanentlyDenied = false});

  final bool permanentlyDenied;
  bool openedSettings = false;

  @override
  Future<bool> isMicrophonePermanentlyDenied() async => permanentlyDenied;

  @override
  Future<bool> openAppSettings() async {
    openedSettings = true;
    return true;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Slice F3: Hot-plug, sample rate negotiation, permission, watchdog', () {
    test(
      'raw constant PCM remains in WAV capture and is not digitally muted',
      () async {
        final driver = _NegotiatingFakeDriver(supportedRates: const {44100});
        final coordinator = AudioPipelineCoordinator(
          sampleRate: 44100,
          silenceWatchdogSamples: 1000,
          audioSourceFactory: (rate) => MicrophoneAudioSource(
            driver: driver,
            sampleRate: rate,
            handleLifecycleEvents: false,
          ),
        );
        addTearDown(coordinator.dispose);
        await coordinator.start(preferences: AppPreferences());

        final data = ByteData(2400);
        for (var offset = 0; offset < data.lengthInBytes; offset += 2) {
          data.setInt16(offset, 1000, Endian.little);
        }
        driver.streamController.add(data.buffer.asUint8List());
        await Future<void>.delayed(const Duration(milliseconds: 30));

        expect(coordinator.isHardwareMuted, isFalse);
        final wav = coordinator.exportWavSnapshot();
        expect(wav, isNotNull);
        expect(
          ByteData.sublistView(wav!).getFloat32(wav.length - 4, Endian.little),
          closeTo(1000 / 32768, 1e-7),
        );
      },
    );

    test('pcm16BytesToFloat32 removes DC offset when removeDcOffset=true', () {
      // Constant +0.5 DC offset (+16384 in int16) plus +/- 0.25 AC
      final bd = ByteData(8)
        ..setInt16(0, 16384 + 8192, Endian.little)
        ..setInt16(2, 16384 - 8192, Endian.little)
        ..setInt16(4, 16384 + 8192, Endian.little)
        ..setInt16(6, 16384 - 8192, Endian.little);
      final floats = pcm16BytesToFloat32(
        bd.buffer.asUint8List(),
        removeDcOffset: true,
      );
      expect(floats[0], closeTo(0.25, 1e-4));
      expect(floats[1], closeTo(-0.25, 1e-4));
    });

    test(
      'MicrophoneAudioSource negotiates fallback sample rate and updates AudioPipelineCoordinator',
      () async {
        final driver = _NegotiatingFakeDriver(supportedRates: const {48000});
        late MicrophoneAudioSource source;
        final coordinator = AudioPipelineCoordinator(
          sampleRate: 44100,
          audioSourceFactory: (sr) {
            source = MicrophoneAudioSource(
              driver: driver,
              sampleRate: sr,
              fallbackSampleRates: const [48000, 22050],
              handleLifecycleEvents: false,
            );
            return source;
          },
        );
        addTearDown(coordinator.dispose);

        await coordinator.start(preferences: AppPreferences());

        expect(driver.attemptedRates, [44100, 48000]);
        expect(source.sampleRate, 48000);
        expect(coordinator.sampleRate, 48000);
        expect(coordinator.isRunning, isTrue);
      },
    );

    test(
      'Peripheral hot-plug restarts stream smoothly without raising idle error',
      () async {
        final driver = _NegotiatingFakeDriver(supportedRates: const {44100});
        final hotPlugCtrl = StreamController<void>.broadcast();
        addTearDown(hotPlugCtrl.close);

        final source = MicrophoneAudioSource(
          driver: driver,
          sampleRate: 44100,
          handleLifecycleEvents: false,
          deviceChangeStream: hotPlugCtrl.stream,
        );
        addTearDown(source.dispose);

        final states = <AudioSourceState>[];
        final rates = <int>[];
        final sub = source.stateStream.listen(states.add);
        final rateSub = source.sampleRateStream.listen(rates.add);
        addTearDown(sub.cancel);
        addTearDown(rateSub.cancel);

        await source.start();
        expect(driver.attemptedRates.length, 1);

        hotPlugCtrl.add(null);
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(driver.stopCount, greaterThanOrEqualTo(1));
        expect(driver.attemptedRates.length, 2);
        expect(source.state, AudioSourceState.recording);
        expect(states.contains(AudioSourceState.idle), isFalse);
        expect(rates, [44100]);
      },
    );

    test(
      'Silence watchdog emits muted warning on continuous zeros and clears on signal',
      () async {
        final driver = _NegotiatingFakeDriver(supportedRates: const {44100});
        final coordinator = AudioPipelineCoordinator(
          sampleRate: 44100,
          silenceWatchdogSamples: 1000,
          audioSourceFactory: (sr) => MicrophoneAudioSource(
            driver: driver,
            sampleRate: sr,
            handleLifecycleEvents: false,
          ),
        );
        addTearDown(coordinator.dispose);

        final mutedEvents = <bool>[];
        final sub = coordinator.hardwareMutedStream.listen(mutedEvents.add);
        addTearDown(sub.cancel);

        await coordinator.start(preferences: AppPreferences());

        // Push 1200 zero samples (2400 zero bytes)
        driver.streamController.add(Uint8List(2400));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(coordinator.isHardwareMuted, isTrue);

        // Push non-zero sample -> clears muted warning
        final nonZero = ByteData(4)
          ..setInt16(0, 1000, Endian.little)
          ..setInt16(2, -1000, Endian.little);
        driver.streamController.add(nonZero.buffer.asUint8List());
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(coordinator.isHardwareMuted, isFalse);
        expect(mutedEvents, containsAllInOrder([true, false]));
      },
    );

    test(
      'Permanently denied permission propagates PermissionDeniedError(isPermanentlyDenied: true)',
      () async {
        final driver = _NegotiatingFakeDriver(hasPerm: false);
        final permService = _FakePermissionService(permanentlyDenied: true);
        final coordinator = AudioPipelineCoordinator(
          permissionService: permService,
          audioSourceFactory: (sr) => MicrophoneAudioSource(
            driver: driver,
            sampleRate: sr,
            permissionService: permService,
            handleLifecycleEvents: false,
          ),
        );
        addTearDown(coordinator.dispose);

        await coordinator.start(preferences: AppPreferences());
        expect(
          coordinator.lastError,
          isA<PermissionDeniedError>().having(
            (e) => e.isPermanentlyDenied,
            'isPermanentlyDenied',
            isTrue,
          ),
        );

        await coordinator.openPermissionSettings();
        expect(permService.openedSettings, isTrue);
      },
    );

    testWidgets(
      'InstrumentTunerScreen renders Settings action for permanent denial and HardwareMutedBanner when muted',
      (tester) async {
        var openedSettings = false;
        await tester.pumpWidget(
          MaterialApp(
            home: InstrumentTunerScreen(
              audioError: const PermissionDeniedError(
                isPermanentlyDenied: true,
              ),
              onRetryAudio: () {},
              onOpenAudioSettings: () => openedSettings = true,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AudioErrorBanner), findsNothing);
        expect(find.byType(AudioErrorActionButton), findsOneWidget);
        await tester.tap(find.byType(AudioErrorActionButton));
        await tester.pumpAndSettle();
        expect(find.text('Settings'), findsOneWidget);
        expect(find.text('Retry'), findsOneWidget);
        await tester.tap(find.text('Settings'));
        await tester.pumpAndSettle();
        expect(openedSettings, isTrue);

        await tester.pumpWidget(
          const MaterialApp(home: InstrumentTunerScreen(isHardwareMuted: true)),
        );
        await tester.pumpAndSettle();

        expect(find.byType(HardwareMutedBanner), findsNothing);
        expect(find.byType(HardwareMutedActionButton), findsOneWidget);
      },
    );
  });
}
