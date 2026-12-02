import 'dart:async';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tuner_flutter/audio/audio_messages.dart';
import 'package:tuner_flutter/audio/audio_pipeline_coordinator.dart';
import 'package:tuner_flutter/audio/audio_source_interface.dart';
import 'package:tuner_flutter/audio/microphone_audio_source.dart';
import 'package:tuner_flutter/data/preferences/app_preferences.dart';

class _CoordinatorFakeMicrophoneDriver implements MicrophoneDriver {
  _CoordinatorFakeMicrophoneDriver({this.initialHasPermission = true});

  final bool initialHasPermission;
  final StreamController<Uint8List> streamController =
      StreamController<Uint8List>.broadcast();

  @override
  Future<bool> hasPermission() async => initialHasPermission;

  @override
  Future<Stream<Uint8List>> startStream(int sampleRate) async =>
      streamController.stream;

  @override
  Future<void> pause() async {}

  @override
  Future<void> resume() async {}

  @override
  Future<void> stop() async {}

  @override
  Future<void> dispose() async {
    await streamController.close();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('AudioPipelineCoordinator Tests', () {
    test('preserves calibrated spectrum power in LineCoordinates', () {
      final spectrum = Float32List.fromList([0.0, 0.1, 0.5, 1.0, 0.2]);
      final coords = AudioPipelineCoordinator.convertSpectrumToLineCoordinates(
        spectrum,
        sampleRate: 44100,
        windowSize: 2048,
        maxFrequency: 5000.0,
      );

      expect(coords, isNotNull);
      expect(coords!.coordinates.length, spectrum.length);
      expect(coords.coordinates[1].dy, closeTo(0.1, 1e-6));
      expect(coords.coordinates[2].dy, closeTo(0.5, 1e-6));
      expect(coords.coordinates[3].dy, 1.0);
    });

    test('converts waveform snapshot to LineCoordinates clamped in [0, 1]', () {
      final snapshot = Float32List.fromList([-1.0, -0.5, 0.0, 0.5, 1.0]);
      final coords = AudioPipelineCoordinator.convertWaveformToLineCoordinates(
        snapshot,
        sampleRate: 44100,
      );

      expect(coords, isNotNull);
      expect(coords!.coordinates.length, snapshot.length);
      // -1.0 maps to 0.5 + 0.5 * (-1.0) = 0.0
      expect(coords.coordinates[0].dy, 0.0);
      // 0.0 maps to 0.5
      expect(coords.coordinates[2].dy, 0.5);
      // 1.0 maps to 1.0
      expect(coords.coordinates[4].dy, 1.0);
    });

    test('can start with MockAudioSource and stop cleanly', () async {
      final coordinator = AudioPipelineCoordinator(sampleRate: 44100);
      final prefs = AppPreferences();

      await coordinator.start(preferences: prefs, forceMock: true);
      expect(coordinator.isRunning, isTrue);

      coordinator.reconfigure(prefs);

      await coordinator.stop();
      expect(coordinator.isRunning, isFalse);
    });

    test(
      'repeated stop/start cycles renew subscriptions without duplication',
      () async {
        final coordinator = AudioPipelineCoordinator(sampleRate: 44100);
        final prefs = AppPreferences();
        var totalResults = 0;
        int? targetResultCount;
        Completer<void>? targetResultsReceived;
        final subscription = coordinator.analysisStream.listen((_) {
          totalResults++;
          final resultCount = targetResultCount;
          final resultCompleter = targetResultsReceived;
          if (resultCount != null &&
              resultCompleter != null &&
              totalResults >= resultCount &&
              !resultCompleter.isCompleted) {
            resultCompleter.complete();
          }
        });

        try {
          for (var cycle = 0; cycle < 3; cycle++) {
            final before = totalResults;
            targetResultCount = before + 2;
            final cycleResultsReceived = Completer<void>();
            targetResultsReceived = cycleResultsReceived;
            await coordinator.start(preferences: prefs, forceMock: true);
            await cycleResultsReceived.future.timeout(
              const Duration(seconds: 5),
              onTimeout: () => throw TestFailure(
                'cycle $cycle did not produce two analysis results',
              ),
            );
            targetResultCount = null;
            targetResultsReceived = null;
            await coordinator.stop();
            expect(coordinator.isRunning, isFalse);
            expect(
              totalResults - before,
              greaterThanOrEqualTo(2),
              reason: 'cycle $cycle should produce fresh analysis results',
            );
          }
        } finally {
          await subscription.cancel();
          await coordinator.dispose();
        }
      },
    );
  });

  group('Slice A Coordinator Error Propagation & Reconfigure Tests', () {
    test('worker configuration failure surfaces an actionable error', () async {
      final coordinator = AudioPipelineCoordinator();
      final prefs = AppPreferences();
      final errorFuture = coordinator.errorStream
          .where((error) => error is AudioProcessingFailedError)
          .first;
      await coordinator.start(preferences: prefs, forceMock: true);
      prefs.windowSizeExponent = 0;
      coordinator.reconfigure(prefs);

      final error = await errorFuture.timeout(const Duration(seconds: 5));
      expect(error, isA<AudioProcessingFailedError>());
      expect(coordinator.isRunning, isFalse);
      await coordinator.dispose();
    });

    test('live input without analysis frames triggers the watchdog', () async {
      final driver = _CoordinatorFakeMicrophoneDriver();
      final coordinator = AudioPipelineCoordinator(
        analysisStallTimeout: const Duration(milliseconds: 120),
        audioSourceFactory: (rate) => MicrophoneAudioSource(
          driver: driver,
          sampleRate: rate,
          handleLifecycleEvents: false,
        ),
      );
      final errorFuture = coordinator.errorStream
          .where((error) => error is AudioProcessingFailedError)
          .first;
      await coordinator.start(preferences: AppPreferences());
      expect(coordinator.isRunning, isTrue);

      final error = await errorFuture.timeout(const Duration(seconds: 5));
      expect(error, isA<AudioProcessingFailedError>());
      expect(coordinator.isRunning, isFalse);
      await coordinator.dispose();
    });

    test(
      'permission denied emits PermissionDeniedError and does not fall back to mock audio',
      () async {
        final driver = _CoordinatorFakeMicrophoneDriver(
          initialHasPermission: false,
        );
        final coordinator = AudioPipelineCoordinator(
          sampleRate: 44100,
          audioSourceFactory: (sr) => MicrophoneAudioSource(
            driver: driver,
            sampleRate: sr,
            handleLifecycleEvents: false,
          ),
        );

        final emittedErrors = <AudioSourceError?>[];
        final emittedResults = <dynamic>[];
        final errSub = coordinator.errorStream.listen(emittedErrors.add);
        final resSub = coordinator.analysisStream.listen(emittedResults.add);

        await coordinator.start(preferences: AppPreferences());
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(coordinator.isRunning, isFalse);
        expect(coordinator.lastError, isA<PermissionDeniedError>());
        expect(emittedErrors.whereType<PermissionDeniedError>(), isNotEmpty);
        expect(emittedResults, isEmpty);

        await errSub.cancel();
        await resSub.cancel();
        await coordinator.dispose();
      },
    );

    test(
      'unexpected stream onDone stops coordinator and reports error',
      () async {
        final driver = _CoordinatorFakeMicrophoneDriver();
        final coordinator = AudioPipelineCoordinator(
          sampleRate: 44100,
          audioSourceFactory: (sr) => MicrophoneAudioSource(
            driver: driver,
            sampleRate: sr,
            handleLifecycleEvents: false,
          ),
        );

        final errorCompleter = Completer<AudioSourceError>();
        final errSub = coordinator.errorStream.listen((err) {
          if (err != null && !errorCompleter.isCompleted) {
            errorCompleter.complete(err);
          }
        });

        await coordinator.start(preferences: AppPreferences());
        expect(coordinator.isRunning, isTrue);

        await driver.streamController.close();
        final err = await errorCompleter.future.timeout(
          const Duration(seconds: 2),
        );
        expect(err, isA<MicrophoneUnavailableError>());
        expect(coordinator.isRunning, isFalse);

        await errSub.cancel();
        await coordinator.dispose();
      },
    );

    test(
      'reconfigure skips isolate reset when only non-DSP preferences change',
      () async {
        final coordinator = AudioPipelineCoordinator(sampleRate: 44100);
        final prefs = AppPreferences();

        final results = <dynamic>[];
        final sub = coordinator.analysisStream.listen(results.add);

        await coordinator.start(preferences: prefs, forceMock: true);
        await Future<void>.delayed(const Duration(milliseconds: 120));
        final countBefore = results.length;

        prefs.setPreferFlat(true);
        coordinator.reconfigure(prefs);

        await Future<void>.delayed(const Duration(milliseconds: 120));
        expect(results.length, greaterThan(countBefore));
        expect(coordinator.isRunning, isTrue);

        await sub.cancel();
        await coordinator.dispose();
      },
    );

    test(
      'supports stride below 128 for small windowSize with high overlap',
      () async {
        final coordinator = AudioPipelineCoordinator(sampleRate: 44100);
        final prefs = AppPreferences();
        prefs.windowSizeExponent = 8; // 256 samples
        prefs.overlapPercent = 75; // stride = 64

        final results = <dynamic>[];
        final sub = coordinator.analysisStream.listen(results.add);

        await coordinator.start(preferences: prefs, forceMock: true);
        await Future<void>.delayed(const Duration(milliseconds: 180));
        await coordinator.stop();

        // At 44100 Hz and stride 64 (~689 fps), 180ms yields well over 40 frames;
        // if clamped to 128 (~344 fps), it would produce noticeably fewer, and at window=128
        // overlap would fail completely. Verify window=256 runs cleanly with stride 64.
        expect(results.length, greaterThanOrEqualTo(30));

        await sub.cancel();
        await coordinator.dispose();
      },
    );

    test(
      'separates GUI cadence and scientific plots from DSP frames',
      () async {
        final coordinator = AudioPipelineCoordinator(sampleRate: 44100);
        final prefs = AppPreferences()
          ..windowSizeExponent = 8
          ..overlapPercent = 75;
        final raw = <AudioAnalysisResult>[];
        final ui = <AudioAnalysisResult>[];
        final rawSub = coordinator.analysisStream.listen(raw.add);
        final uiSub = coordinator.uiAnalysisStream.listen(ui.add);

        try {
          await coordinator.start(preferences: prefs, forceMock: true);
          await Future<void>.delayed(const Duration(milliseconds: 180));
          expect(raw.length, greaterThanOrEqualTo(30));
          expect(ui, isNotEmpty);
          expect(ui.length, lessThan(raw.length));
          expect(
            raw.every((frame) => frame.spectrumAmplitudes == null),
            isTrue,
          );
          expect(raw.every((frame) => frame.correlationValues == null), isTrue);

          final scientificFrame = coordinator.uiAnalysisStream.firstWhere(
            (frame) =>
                frame.spectrumAmplitudes != null &&
                frame.correlationValues != null &&
                frame.waveformSnapshot != null,
          );
          prefs.scientificMode = true;
          coordinator.reconfigure(prefs);
          await scientificFrame.timeout(const Duration(seconds: 3));
        } finally {
          await rawSub.cancel();
          await uiSub.cancel();
          await coordinator.dispose();
        }
      },
    );
  });
}
