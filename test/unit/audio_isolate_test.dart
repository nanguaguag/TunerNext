import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/audio/audio_messages.dart';
import 'package:tuner_flutter/audio/audio_processing_isolate.dart';
import 'package:tuner_flutter/audio/mock_audio_source.dart';
import 'package:tuner_flutter/domain/models/dsp_enums.dart';

void main() {
  group('AudioProcessingIsolate Lifecycle & Initialization Tests', () {
    test(
      'Initializes, connects via handshake, and gracefully disposes',
      () async {
        final isolate = AudioProcessingIsolate();
        expect(isolate.isInitialized, isFalse);
        expect(isolate.isDisposed, isFalse);

        await isolate.start(sampleRate: 44100, windowSize: 1024, stride: 256);

        expect(isolate.isInitialized, isTrue);
        expect(isolate.isDisposed, isFalse);

        // Subsequent start call is idempotent
        await isolate.start();
        expect(isolate.isInitialized, isTrue);

        await isolate.dispose();
        expect(isolate.isInitialized, isFalse);
        expect(isolate.isDisposed, isTrue);

        // Calling dispose again is idempotent
        await isolate.dispose();
        expect(isolate.isDisposed, isTrue);

        // Starting after disposal throws StateError
        expect(() => isolate.start(), throwsA(isA<StateError>()));
      },
    );
  });

  group('End-to-End DSP Worker Pitch Detection Tests', () {
    test(
      'sample-rate changes discard partial windows from the old stream',
      () async {
        final isolate = AudioProcessingIsolate();
        await isolate.start(
          sampleRate: 44100,
          windowSize: 512,
          stride: 512,
          includeSpectrum: false,
          includeWaveformSnapshot: false,
        );
        try {
          final results = <AudioAnalysisResult>[];
          final subscription = isolate.unthrottledResultStream.listen(
            results.add,
          );
          addTearDown(subscription.cancel);

          isolate.postSamples(Float32List.fromList(List.filled(256, 0.5)));
          isolate.configure(sampleRate: 48000);
          isolate.postSamples(Float32List(256));
          await Future<void>.delayed(const Duration(milliseconds: 30));
          expect(results, isEmpty);

          final firstNewFrame = isolate.unthrottledResultStream.first;
          isolate.postSamples(Float32List(256));
          final result = await firstNewFrame.timeout(
            const Duration(seconds: 5),
          );
          expect(result.sampleRate, 48000);
          expect(result.isSilence, isTrue);
        } finally {
          await isolate.dispose();
        }
      },
    );

    test('Each waveform snapshot belongs to its analysis window', () async {
      final isolate = AudioProcessingIsolate();
      await isolate.start(
        sampleRate: 48000,
        windowSize: 2048,
        stride: 2048,
        snapshotSize: 1024,
      );

      try {
        final resultsFuture = isolate.unthrottledResultStream.take(2).toList();
        final samples = Float32List(4096);
        for (var i = 0; i < 2048; i++) {
          samples[i] = 0.5;
        }
        isolate.postSamples(samples);

        final results = await resultsFuture.timeout(const Duration(seconds: 5));
        expect(results.first.waveformSnapshot, everyElement(0.5));
        expect(results.last.waveformSnapshot, everyElement(0.0));
      } finally {
        await isolate.dispose();
      }
    });

    test(
      'PCM input backlog stays bounded and reports discarded samples',
      () async {
        final isolate = AudioProcessingIsolate();
        await isolate.start(sampleRate: 44100, windowSize: 512, stride: 512);
        try {
          isolate.postSamples(Float32List(1024));
          for (var i = 0; i < 4; i++) {
            isolate.postSamples(Float32List(44100));
          }
          expect(isolate.pendingSampleCount, lessThanOrEqualTo(44100 * 3));
          expect(isolate.droppedSampleCount, 44100);
          isolate.clearPendingSamples();
          expect(isolate.pendingSampleCount, 0);
          expect(isolate.droppedSampleCount, 44100 * 4);
        } finally {
          await isolate.dispose();
        }
      },
    );

    test(
      'Sustained input keeps worker responsive without stream errors',
      () async {
        final isolate = AudioProcessingIsolate();
        await isolate.start(
          sampleRate: 44100,
          windowSize: 512,
          stride: 128,
          algorithm: PitchAlgorithm.mpm,
          includeSpectrum: false,
          includeWaveformSnapshot: false,
        );
        var resultCount = 0;
        final errors = <WorkerErrorMessage>[];
        final enoughResults = Completer<void>();
        final resultSubscription = isolate.unthrottledResultStream.listen((_) {
          resultCount++;
          if (resultCount >= 750 && !enoughResults.isCompleted) {
            enoughResults.complete();
          }
        });
        final errorSubscription = isolate.errorStream.listen(errors.add);
        final source = MockAudioSource(
          sampleRate: 44100,
          initialSignal: const MockSineWaveSignal(
            frequency: 440,
            amplitude: 0.6,
          ),
        );

        try {
          for (var i = 0; i < 800; i++) {
            isolate.postSamples(source.generateBuffer(128));
            await Future<void>.delayed(const Duration(milliseconds: 1));
          }
          await enoughResults.future.timeout(const Duration(seconds: 10));
          expect(resultCount, greaterThanOrEqualTo(750));
          expect(errors, isEmpty);
        } finally {
          await resultSubscription.cancel();
          await errorSubscription.cancel();
          await isolate.dispose();
        }
      },
    );

    test(
      'Detects A4 (440 Hz) sine wave accurately on background thread',
      () async {
        final isolate = AudioProcessingIsolate();
        await isolate.start(
          sampleRate: 44100,
          windowSize: 2048,
          stride: 512,
          algorithm: PitchAlgorithm.mpm,
        );

        final results = <AudioAnalysisResult>[];
        final completer = Completer<void>();

        final sub = isolate.unthrottledResultStream.listen((result) {
          results.add(result);
          if (results.length >= 3 && !completer.isCompleted) {
            completer.complete();
          }
        });

        // Generate 440 Hz sine wave frames using MockAudioSource
        final source = MockAudioSource(
          sampleRate: 44100,
          initialSignal: const MockSineWaveSignal(
            frequency: 440.0,
            amplitude: 0.9,
          ),
        );

        // Push 4 blocks of 1024 samples = 4096 samples
        for (var i = 0; i < 4; i++) {
          final block = source.generateBuffer(1024);
          isolate.postSamples(block);
        }

        await completer.future.timeout(const Duration(seconds: 5));
        await sub.cancel();
        await isolate.dispose();

        expect(results.length, greaterThanOrEqualTo(3));
        for (final r in results) {
          expect(r.isSilence, isFalse);
          expect(r.algorithm, PitchAlgorithm.mpm);
          expect(r.confidence, greaterThan(0.8));
          expect(r.smoothedFrequency, closeTo(440.0, 0.5));
          expect(r.waveformSnapshot, isNotNull);
          expect(r.waveformSnapshot!.length, 1024);
        }
      },
    );

    test('Correctly identifies silence from silent input frames', () async {
      final isolate = AudioProcessingIsolate();
      await isolate.start(sampleRate: 44100, windowSize: 1024, stride: 512);

      final results = <AudioAnalysisResult>[];
      final completer = Completer<void>();

      final sub = isolate.unthrottledResultStream.listen((result) {
        results.add(result);
        if (results.length >= 2 && !completer.isCompleted) {
          completer.complete();
        }
      });

      // Push silent blocks
      for (var i = 0; i < 4; i++) {
        isolate.postSamples(Float32List(512));
      }

      await completer.future.timeout(const Duration(seconds: 5));
      await sub.cancel();
      await isolate.dispose();

      expect(results.length, greaterThanOrEqualTo(2));
      for (final r in results) {
        expect(r.isSilence, isTrue);
        expect(r.rawFrequency, 0.0);
        expect(r.smoothedFrequency, 0.0);
        expect(r.confidence, 0.0);
      }
    });
  });

  group('Runtime Configuration & FFT Spectrum Tests', () {
    test(
      'Repeated window and sample-rate reconfiguration keeps worker live',
      () async {
        final isolate = AudioProcessingIsolate();
        await isolate.start(
          sampleRate: 44100,
          windowSize: 1024,
          stride: 256,
          includeSpectrum: true,
          includeWaveformSnapshot: true,
          snapshotSize: 1024,
          maxFps: null,
        );

        final results = <AudioAnalysisResult>[];
        final errors = <WorkerErrorMessage>[];
        final subscription = isolate.unthrottledResultStream.listen(
          results.add,
        );
        final errorSubscription = isolate.errorStream.listen(errors.add);

        const configurations = [
          (48000, 2048, 512, PitchAlgorithm.twm),
          (22050, 512, 128, PitchAlgorithm.classic),
          (44100, 1024, 256, PitchAlgorithm.mpm),
          (32000, 4096, 1024, PitchAlgorithm.mpm),
          (44100, 1024, 256, PitchAlgorithm.twm),
        ];

        for (final (sampleRate, windowSize, stride, algorithm)
            in configurations) {
          final resultCompleter = Completer<AudioAnalysisResult>();
          final expectedSpectrumSize = windowSize ~/ 2 + 1;
          final observedSubscription = isolate.unthrottledResultStream.listen((
            result,
          ) {
            if (result.algorithm == algorithm &&
                result.spectrumAmplitudes?.length == expectedSpectrumSize &&
                result.waveformSnapshot?.length == windowSize &&
                !resultCompleter.isCompleted) {
              resultCompleter.complete(result);
            }
          });

          isolate.configure(
            sampleRate: sampleRate,
            windowSize: windowSize,
            stride: stride,
            algorithm: algorithm,
            includeSpectrum: true,
            includeWaveformSnapshot: true,
            snapshotSize: windowSize,
          );
          final source = MockAudioSource(
            sampleRate: sampleRate,
            initialSignal: const MockSineWaveSignal(
              frequency: 440,
              amplitude: 0.8,
            ),
          );
          for (var i = 0; i < 12; i++) {
            isolate.postSamples(source.generateBuffer(windowSize ~/ 2));
          }

          final AudioAnalysisResult result;
          try {
            result = await resultCompleter.future.timeout(
              const Duration(seconds: 5),
            );
          } on TimeoutException {
            throw TestFailure(
              'No $algorithm result with windowSize=$windowSize, '
              'spectrumSize=$expectedSpectrumSize. '
              'Recent frames: ${results.map((r) => (r.algorithm, r.spectrumAmplitudes?.length, r.waveformSnapshot?.length)).toList()}',
            );
          }
          expect(result.isSilence, isFalse);
          expect(result.smoothedFrequency, closeTo(440, 2));
          await observedSubscription.cancel();
        }

        // Reset after repeated reconfiguration; silence must not retain pitch history.
        final silenceCompleter = Completer<AudioAnalysisResult>();
        final silenceSubscription = isolate.unthrottledResultStream.listen((
          result,
        ) {
          if (result.isSilence && !silenceCompleter.isCompleted) {
            silenceCompleter.complete(result);
          }
        });
        isolate.reset();
        for (var i = 0; i < 8; i++) {
          isolate.postSamples(Float32List(512));
        }
        final silence = await silenceCompleter.future.timeout(
          const Duration(seconds: 5),
        );
        expect(silence.smoothedFrequency, 0);
        expect(errors, isEmpty);
        expect(results, isNotEmpty);

        await silenceSubscription.cancel();
        await subscription.cancel();
        await errorSubscription.cancel();
        await isolate.dispose();
      },
    );

    test(
      'Switches algorithm dynamically and generates FFT magnitude spectrum',
      () async {
        final isolate = AudioProcessingIsolate();
        await isolate.start(
          sampleRate: 44100,
          windowSize: 1024,
          stride: 512,
          algorithm: PitchAlgorithm.mpm,
          includeSpectrum: false,
        );

        final results = <AudioAnalysisResult>[];
        final completer = Completer<void>();

        final sub = isolate.unthrottledResultStream.listen((result) {
          results.add(result);
          if (results.any(
            (r) =>
                r.algorithm == PitchAlgorithm.twm &&
                r.spectrumAmplitudes != null,
          )) {
            if (!completer.isCompleted) completer.complete();
          }
        });

        final source = MockAudioSource(
          sampleRate: 44100,
          initialSignal: const MockSineWaveSignal(
            frequency: 330.0,
            amplitude: 0.8,
          ),
        );

        // Configure to TWM and enable spectrum
        isolate.configure(algorithm: PitchAlgorithm.twm, includeSpectrum: true);

        // Send audio data
        for (var i = 0; i < 6; i++) {
          isolate.postSamples(source.generateBuffer(512));
          await Future<void>.delayed(const Duration(milliseconds: 10));
        }

        await completer.future.timeout(const Duration(seconds: 5));
        await sub.cancel();
        await isolate.dispose();

        final twmWithSpectrum = results.firstWhere(
          (r) =>
              r.algorithm == PitchAlgorithm.twm && r.spectrumAmplitudes != null,
        );

        expect(twmWithSpectrum.algorithm, PitchAlgorithm.twm);
        expect(twmWithSpectrum.spectrumAmplitudes, isNotNull);
        // N/2 + 1 frequency bins for 1024-point FFT = 513
        expect(twmWithSpectrum.spectrumAmplitudes!.length, 513);
      },
    );

    test('reset clears internal state safely', () async {
      final isolate = AudioProcessingIsolate();
      await isolate.start(sampleRate: 44100, windowSize: 1024, stride: 256);

      final source = MockAudioSource(
        sampleRate: 44100,
        initialSignal: const MockSineWaveSignal(frequency: 440.0),
      );

      isolate.postSamples(source.generateBuffer(512));
      isolate.reset();
      isolate.postSamples(source.generateBuffer(512));

      await Future<void>.delayed(const Duration(milliseconds: 50));
      await isolate.dispose();
    });
  });

  group('UI Rate-Limiting & Throttler Tests', () {
    test(
      'throttledResultStream rate-limits high-frequency results for UI stability',
      () async {
        final isolate = AudioProcessingIsolate();
        // Configure maxFps to 10 FPS (100ms interval)
        await isolate.start(
          sampleRate: 44100,
          windowSize: 512,
          stride: 128,
          maxFps: 10,
        );

        final unthrottled = <AudioAnalysisResult>[];
        final throttled = <AudioAnalysisResult>[];

        final sub1 = isolate.unthrottledResultStream.listen(unthrottled.add);
        final sub2 = isolate.throttledResultStream.listen(throttled.add);

        final source = MockAudioSource(
          sampleRate: 44100,
          initialSignal: const MockSineWaveSignal(frequency: 440.0),
        );

        // Burst 30 frames rapidly (equivalent to ~30 analysis windows)
        for (var i = 0; i < 15; i++) {
          isolate.postSamples(source.generateBuffer(256));
        }

        // Wait a short time for processing
        await Future<void>.delayed(const Duration(milliseconds: 150));

        await sub1.cancel();
        await sub2.cancel();
        await isolate.dispose();

        expect(unthrottled.length, greaterThanOrEqualTo(10));
        // Throttled stream rate-limited to 10 FPS should have fewer emissions
        expect(throttled.length, lessThan(unthrottled.length));
      },
    );

    test(
      'Disabling throttle causes throttled stream to receive all emissions',
      () async {
        final isolate = AudioProcessingIsolate();
        // maxFps null disables throttling
        await isolate.start(
          sampleRate: 44100,
          windowSize: 512,
          stride: 256,
          maxFps: null,
        );

        final unthrottled = <AudioAnalysisResult>[];
        final throttled = <AudioAnalysisResult>[];

        final sub1 = isolate.unthrottledResultStream.listen(unthrottled.add);
        final sub2 = isolate.throttledResultStream.listen(throttled.add);

        isolate.postSamples(Float32List(1024));

        await Future<void>.delayed(const Duration(milliseconds: 50));

        await sub1.cancel();
        await sub2.cancel();
        await isolate.dispose();

        expect(unthrottled.length, throttled.length);
      },
    );
  });

  group('Slice A Stability & Lifecycle Regression Tests', () {
    test(
      'dispose() called concurrently with start() does not hang and leaves uninitialized',
      () async {
        final isolate = AudioProcessingIsolate();
        final startFuture = isolate.start(
          sampleRate: 44100,
          windowSize: 1024,
          stride: 256,
        );
        await isolate.dispose();
        await startFuture.timeout(const Duration(seconds: 3));

        expect(isolate.isDisposed, isTrue);
        expect(isolate.isInitialized, isFalse);
      },
    );

    test(
      'invalid non-power-of-two windowSize emits WorkerErrorMessage and keeps worker alive',
      () async {
        final isolate = AudioProcessingIsolate();
        await isolate.start(
          sampleRate: 44100,
          windowSize: 1024,
          stride: 256,
          maxFps: null,
        );

        final errors = <WorkerErrorMessage>[];
        final errorCompleter = Completer<void>();
        final errSub = isolate.errorStream.listen((err) {
          errors.add(err);
          if (!errorCompleter.isCompleted) errorCompleter.complete();
        });

        isolate.configure(windowSize: 1000);
        await errorCompleter.future.timeout(const Duration(seconds: 3));
        expect(errors, isNotEmpty);

        final resultCompleter = Completer<AudioAnalysisResult>();
        final resSub = isolate.unthrottledResultStream.listen((res) {
          if (!res.isSilence && !resultCompleter.isCompleted) {
            resultCompleter.complete(res);
          }
        });

        final source = MockAudioSource(
          sampleRate: 44100,
          initialSignal: const MockSineWaveSignal(frequency: 440.0),
        );
        for (var i = 0; i < 4; i++) {
          isolate.postSamples(source.generateBuffer(512));
        }

        final result = await resultCompleter.future.timeout(
          const Duration(seconds: 3),
        );
        expect(result.smoothedFrequency, closeTo(440.0, 2.0));

        await resSub.cancel();
        await errSub.cancel();
        await isolate.dispose();
      },
    );

    test(
      'configure() with unchanged windowSize preserves buffered audio in worker ring buffer',
      () async {
        final isolate = AudioProcessingIsolate();
        await isolate.start(
          sampleRate: 44100,
          windowSize: 1024,
          stride: 256,
          maxFps: null,
        );

        final source = MockAudioSource(
          sampleRate: 44100,
          initialSignal: const MockSineWaveSignal(frequency: 440.0),
        );

        // Buffer 768 samples (less than 1024 window).
        isolate.postSamples(source.generateBuffer(768));
        await Future<void>.delayed(const Duration(milliseconds: 30));

        // Reconfigure non-window parameter while passing same windowSize.
        isolate.configure(windowSize: 1024, sensitivity: 65);

        final resultCompleter = Completer<AudioAnalysisResult>();
        final sub = isolate.unthrottledResultStream.listen((res) {
          if (!resultCompleter.isCompleted) resultCompleter.complete(res);
        });

        // Adding 256 more samples completes 1024 only if the 768 samples were NOT wiped!
        isolate.postSamples(source.generateBuffer(256));
        final result = await resultCompleter.future.timeout(
          const Duration(seconds: 3),
        );
        expect(result.isSilence, isFalse);

        await sub.cancel();
        await isolate.dispose();
      },
    );

    test(
      'throttledResultStream delivers silence transition immediately within throttle window',
      () async {
        final isolate = AudioProcessingIsolate();
        await isolate.start(
          sampleRate: 44100,
          windowSize: 512,
          stride: 512,
          maxFps: 1, // 1000ms throttle interval
        );

        final throttled = <AudioAnalysisResult>[];
        final silenceAfterTone = Completer<void>();
        final sub = isolate.throttledResultStream.listen((res) {
          throttled.add(res);
          if (throttled.length >= 2 &&
              res.isSilence &&
              !silenceAfterTone.isCompleted) {
            silenceAfterTone.complete();
          }
        });

        final source = MockAudioSource(
          sampleRate: 44100,
          initialSignal: const MockSineWaveSignal(frequency: 440.0),
        );
        isolate.postSamples(source.generateBuffer(512));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        // Push silent window well inside the 1000ms throttle interval
        isolate.postSamples(Float32List(512));

        await silenceAfterTone.future.timeout(const Duration(seconds: 3));
        expect(throttled.first.isSilence, isFalse);
        expect(throttled.last.isSilence, isTrue);

        await sub.cancel();
        await isolate.dispose();
      },
    );
  });
}
