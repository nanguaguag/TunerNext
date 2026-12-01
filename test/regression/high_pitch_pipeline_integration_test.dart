import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/audio/audio_messages.dart';
import 'package:tuner_flutter/audio/audio_processing_isolate.dart';
import 'package:tuner_flutter/domain/models/dsp_enums.dart';
import 'package:tuner_flutter/dsp/analysis/offline_audio_analyzer.dart';

import '../support/acoustic_signals.dart';
import '../support/pitch_metrics.dart';

void main() {
  test(
    'live worker and offline MPM retain a 3500 Hz missing-fundamental vibrato',
    () async {
      const rate = 48000, size = 2048, hop = 1024;
      final samples = bowedTone(
        length: rate,
        sampleRate: rate,
        frequency: 3500,
        vibratoCents: 40,
        harmonics: [0, 0.6, 0.3],
      );
      final frameCount = (samples.length - size) ~/ hop + 1;
      final worker = AudioProcessingIsolate();
      final results = <AudioAnalysisResult>[];
      final errors = <WorkerErrorMessage>[];
      final done = Completer<void>();
      final subscription = worker.unthrottledResultStream.listen((result) {
        results.add(result);
        if (results.length == frameCount && !done.isCompleted) {
          done.complete();
        }
      });
      final errorSubscription = worker.errorStream.listen(errors.add);
      try {
        await worker.start(
          sampleRate: rate,
          windowSize: size,
          stride: hop,
          algorithm: PitchAlgorithm.mpm,
          includeWaveformSnapshot: false,
          maxFps: null,
        );
        for (var offset = 0; offset < samples.length; offset += size) {
          final end = offset + size < samples.length
              ? offset + size
              : samples.length;
          worker.postSamples(Float32List.sublistView(samples, offset, end));
        }
        await done.future.timeout(const Duration(seconds: 5));
        expect(errors, isEmpty);
        expect(results.length, frameCount);
        final rawErrors = <double>[];
        final smoothErrors = <double>[];
        for (var i = 0; i < frameCount; i++) {
          expect(results[i].isSilence, isFalse);
          final time = (i * hop + (size - 1) / 2) / rate;
          final expected = vibratoCentsAt(time, 40, 6);
          rawErrors.add(
            (centsOf(results[i].rawFrequency, 3500) - expected).abs(),
          );
          smoothErrors.add(
            (centsOf(results[i].smoothedFrequency, 3500) - expected).abs(),
          );
        }
        expect(percentile95(rawErrors), lessThan(3));
        expect(percentile95(smoothErrors), lessThan(8));
        final offline = await OfflineAudioAnalyzer.analyze(
          samples: samples,
          sampleRate: rate,
          windowSize: size,
          stride: hop,
          algorithm: PitchAlgorithm.mpm,
        );
        expect(offline.frames.length, frameCount + 1);
        expect(offline.frames.last.isPartialWindow, isTrue);
        for (var i = 0; i < frameCount; i++) {
          expect(offline.frames[i].isPartialWindow, isFalse);
          expect(
            offline.frames[i].frequency,
            closeTo(results[i].smoothedFrequency, 1e-6),
          );
        }
      } finally {
        await subscription.cancel();
        await errorSubscription.cancel();
        await worker.dispose();
      }
    },
  );
}
