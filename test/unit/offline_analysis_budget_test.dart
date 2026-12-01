import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/dsp/analysis/offline_audio_analyzer.dart';

void main() {
  test(
    'rejects excessive frame and retained-spectrum budgets before spawning',
    () async {
      await expectLater(
        OfflineAudioAnalyzer.analyze(
          samples: Float32List(100001),
          sampleRate: 48000,
          stride: 1,
          includeSpectra: false,
        ),
        throwsFormatException,
      );
      await expectLater(
        OfflineAudioAnalyzer.analyze(
          samples: Float32List(5000),
          sampleRate: 48000,
          windowSize: 4096,
          stride: 1,
          includeSpectra: true,
        ),
        throwsFormatException,
      );
    },
  );

  test(
    'cancel kills in-flight analysis and never returns a partial result',
    () async {
      final cancellation = OfflineAnalysisCancellation();
      final future = OfflineAudioAnalyzer.analyze(
        samples: Float32List(48000),
        sampleRate: 48000,
        windowSize: 4096,
        stride: 512,
        includeSpectra: false,
        cancellation: cancellation,
      );
      cancellation.cancel();
      await expectLater(future, throwsA(isA<OfflineAnalysisCancelled>()));
      expect(cancellation.isCancelled, isTrue);
    },
  );

  test(
    'cancellable analysis returns a complete result when not cancelled',
    () async {
      final result = await OfflineAudioAnalyzer.analyze(
        samples: Float32List(4096),
        sampleRate: 48000,
        windowSize: 2048,
        stride: 512,
        includeSpectra: false,
        cancellation: OfflineAnalysisCancellation(),
      );
      expect(result.frames, isNotEmpty);
      expect(result.durationSeconds, closeTo(4096 / 48000, 1e-10));
    },
  );
}
