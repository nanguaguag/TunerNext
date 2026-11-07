import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/audio/audio_messages.dart';
import 'package:tuner_flutter/audio/audio_processing_isolate.dart';
import 'package:tuner_flutter/domain/models/dsp_enums.dart';
import 'package:tuner_flutter/dsp/analysis/offline_audio_analyzer.dart';

import '../support/acoustic_signals.dart';

void main() {
  const size = 2048;
  const rate = 44100;
  List<Float32List> frames() {
    final white = gaussianNoise(3 * size);
    final pink = pinkNoise(3 * size);
    return [
      for (var i = 0; i < 3; i++) white.sublist(i * size, (i + 1) * size),
      ...List.generate(2, (_) => bowedTone(length: size, frequency: 440)),
      for (var i = 0; i < 3; i++) pink.sublist(i * size, (i + 1) * size),
      Float32List(size),
      ...List.generate(2, (_) => bowedTone(length: size, frequency: 3500)),
    ];
  }

  bool shouldBeSilent(int index) => index < 3 || (index >= 5 && index <= 8);

  for (final algorithm in [
    PitchAlgorithm.mpm,
    PitchAlgorithm.classic,
    PitchAlgorithm.twm,
  ]) {
    test(
      '$algorithm worker emits noise gaps and immediate valid onsets',
      () async {
        final worker = AudioProcessingIsolate();
        final inputs = frames();
        final results = <AudioAnalysisResult>[];
        final errors = <WorkerErrorMessage>[];
        final completed = Completer<void>();
        final subscription = worker.unthrottledResultStream.listen((result) {
          results.add(result);
          if (results.length == inputs.length && !completed.isCompleted) {
            completed.complete();
          }
        });
        final errorSubscription = worker.errorStream.listen(errors.add);
        try {
          await worker.start(
            sampleRate: rate,
            windowSize: size,
            stride: size,
            algorithm: algorithm,
            includeWaveformSnapshot: false,
            maxFps: null,
          );
          for (final input in inputs) {
            worker.postSamples(input);
          }
          await completed.future.timeout(const Duration(seconds: 5));
          expect(errors, isEmpty);
          expect(results.length, inputs.length);
          for (var i = 0; i < results.length; i++) {
            final result = results[i];
            expect(result.isSilence, shouldBeSilent(i), reason: 'frame=$i');
            if (shouldBeSilent(i)) {
              expect(result.rawFrequency, 0);
              expect(result.smoothedFrequency, 0);
            } else {
              final expected = i < 5 ? 440 : 3500;
              expect(
                result.smoothedFrequency,
                inInclusiveRange(expected * 0.99, expected * 1.01),
              );
            }
          }
        } finally {
          await subscription.cancel();
          await errorSubscription.cancel();
          await worker.dispose();
        }
      },
    );

    test('$algorithm offline analyzer uses the same noise gate', () async {
      final inputs = frames();
      final result = await OfflineAudioAnalyzer.analyze(
        samples: Float32List.fromList(inputs.expand((frame) => frame).toList()),
        sampleRate: rate,
        windowSize: size,
        stride: size,
        algorithm: algorithm,
      );
      expect(result.frames.length, inputs.length);
      for (var i = 0; i < result.frames.length; i++) {
        final frame = result.frames[i];
        expect(frame.isSilence, shouldBeSilent(i), reason: 'frame=$i');
        if (frame.isSilence) {
          expect(frame.frequency, 0);
        } else {
          final expected = i < 5 ? 440 : 3500;
          expect(
            frame.frequency,
            inInclusiveRange(expected * 0.99, expected * 1.01),
          );
        }
      }
    });
  }
}
