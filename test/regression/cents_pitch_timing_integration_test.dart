import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/audio/audio_messages.dart';
import 'package:tuner_flutter/audio/audio_processing_isolate.dart';
import 'package:tuner_flutter/domain/models/dsp_enums.dart';
import 'package:tuner_flutter/dsp/analysis/offline_audio_analyzer.dart';
import 'package:tuner_flutter/dsp/pipeline/tuner_dsp_pipeline.dart';

import '../support/acoustic_signals.dart';

void main() {
  for (final hop in [256, 1024]) {
    test(
      'worker and offline smoothing use the actual $hop sample hop',
      () async {
        const rate = 48000, size = 2048;
        final samples = bowedTone(
          length: rate,
          sampleRate: rate,
          frequency: 3500,
          vibratoCents: 40,
          vibratoHz: 7,
        );
        final pipeline = TunerDspPipeline(algorithm: PitchAlgorithm.twm);
        final expected = <double>[];
        for (var offset = 0; offset + size <= samples.length; offset += hop) {
          expected.add(
            pipeline
                .process(
                  samples.sublist(offset, offset + size),
                  sampleRate: rate,
                  hopSize: hop,
                )
                .smoothedFrequency,
          );
        }
        final worker = AudioProcessingIsolate();
        final observed = <AudioAnalysisResult>[];
        final errors = <WorkerErrorMessage>[];
        final done = Completer<void>();
        final subscription = worker.unthrottledResultStream.listen((result) {
          observed.add(result);
          if (observed.length == expected.length && !done.isCompleted) {
            done.complete();
          }
        });
        final errorSubscription = worker.errorStream.listen(errors.add);
        try {
          await worker.start(
            sampleRate: rate,
            windowSize: size,
            stride: hop,
            algorithm: PitchAlgorithm.twm,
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
          expect(observed.length, expected.length);
          for (var i = 0; i < expected.length; i++) {
            expect(observed[i].isSilence, isFalse);
            expect(observed[i].smoothedFrequency, closeTo(expected[i], 1e-6));
          }
        } finally {
          await subscription.cancel();
          await errorSubscription.cancel();
          await worker.dispose();
        }
        final offline = await OfflineAudioAnalyzer.analyze(
          samples: samples,
          sampleRate: rate,
          windowSize: size,
          stride: hop,
          algorithm: PitchAlgorithm.twm,
        );
        expect(offline.frames.length, expected.length + 1);
        expect(offline.frames.last.isPartialWindow, isTrue);
        for (var i = 0; i < expected.length; i++) {
          expect(offline.frames[i].isPartialWindow, isFalse);
          expect(offline.frames[i].frequency, closeTo(expected[i], 1e-6));
        }
      },
    );
  }
}
