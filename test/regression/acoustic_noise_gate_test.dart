import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/domain/models/dsp_enums.dart';
import 'package:tuner_flutter/dsp/pipeline/tuner_dsp_pipeline.dart';

import '../support/acoustic_signals.dart';

void main() {
  const sampleRate = 44100;
  const frameSize = 2048;

  for (final algorithm in PitchAlgorithm.values) {
    group('$algorithm acoustic noise rejection', () {
      for (final rms in [0.001, 0.02, 0.1]) {
        test('Gaussian white noise RMS $rms is always unpitched', () {
          final pipeline = TunerDspPipeline(
            algorithm: algorithm,
            sensitivity: 100,
          );
          for (final seed in [7, 42, 2026]) {
            final noise = gaussianNoise(frameSize * 12, seed: seed, rms: rms);
            for (
              var offset = 0;
              offset + frameSize <= noise.length;
              offset += 512
            ) {
              final result = pipeline.process(
                noise.sublist(offset, offset + frameSize),
                sampleRate: sampleRate,
              );
              expect(
                result.isSilence,
                isTrue,
                reason: 'seed=$seed offset=$offset',
              );
              expect(result.rawFrequency, 0);
              expect(result.smoothedFrequency, 0);
            }
          }
        });
      }

      test('pink noise above the energy gate is unpitched', () {
        final pipeline = TunerDspPipeline(
          algorithm: algorithm,
          sensitivity: 100,
        );
        for (final seed in [7, 42, 2026]) {
          final noise = pinkNoise(frameSize * 12, seed: seed, rms: 0.02);
          for (
            var offset = 0;
            offset + frameSize <= noise.length;
            offset += 512
          ) {
            final result = pipeline.process(
              noise.sublist(offset, offset + frameSize),
              sampleRate: sampleRate,
            );
            expect(
              result.isSilence,
              isTrue,
              reason: 'seed=$seed offset=$offset',
            );
            expect(result.rawFrequency, 0);
            expect(result.smoothedFrequency, 0);
          }
        }
      });

      test('DC offset cannot masquerade as a musical tone', () {
        final pipeline = TunerDspPipeline(
          algorithm: algorithm,
          sensitivity: 100,
        );
        final result = pipeline.process(
          Float32List.fromList(List.filled(frameSize, 0.2)),
          sampleRate: sampleRate,
        );
        expect(result.isSilence, isTrue);
        expect(result.rawFrequency, 0);
        expect(result.smoothedFrequency, 0);
      });

      test('non-finite PCM is rejected and next valid tone recovers', () {
        final pipeline = TunerDspPipeline(algorithm: algorithm);
        final tone = bowedTone(length: frameSize, frequency: 440);
        for (final value in [
          double.nan,
          double.infinity,
          double.negativeInfinity,
        ]) {
          final invalid = Float32List.fromList(tone)..[100] = value;
          final result = pipeline.process(invalid, sampleRate: sampleRate);
          expect(result.isSilence, isTrue);
          expect(result.rawFrequency, 0);
          expect(result.smoothedFrequency, 0);
          expect(result.rms.isFinite, isTrue);
          final recovered = pipeline.process(tone, sampleRate: sampleRate);
          expect(recovered.isSilence, isFalse);
          expect(recovered.rawFrequency, closeTo(440, 2));
        }
      });

      test('zero PCM and a one-frame noise gap reset all pitch history', () {
        final pipeline = TunerDspPipeline(algorithm: algorithm);
        final oldTone = bowedTone(length: frameSize, frequency: 440);
        final newTone = bowedTone(length: frameSize, frequency: 3500);
        for (final gap in [
          Float32List(frameSize),
          gaussianNoise(frameSize, rms: 0.1),
        ]) {
          for (var i = 0; i < 4; i++) {
            pipeline.process(oldTone, sampleRate: sampleRate);
          }
          final muted = pipeline.process(gap, sampleRate: sampleRate);
          expect(muted.isSilence, isTrue);
          expect(muted.smoothedFrequency, 0);
          final onset = pipeline.process(newTone, sampleRate: sampleRate);
          expect(onset.isSilence, isFalse);
          expect(onset.smoothedFrequency, closeTo(onset.rawFrequency, 0.01));
          expect(onset.rawFrequency, inInclusiveRange(3400, 3600));
        }
      });

      test('DC bias does not change a weak valid tone or caller PCM', () {
        final tone = bowedTone(length: frameSize, frequency: 880, rms: 0.002);
        final biased = Float32List.fromList([
          for (final sample in tone) sample + 0.1,
        ]);
        final original = Float32List.fromList(biased);
        final pipeline = TunerDspPipeline(
          algorithm: algorithm,
          sensitivity: 100,
        );
        final clean = pipeline.process(tone, sampleRate: sampleRate);
        pipeline.reset();
        final withBias = pipeline.process(biased, sampleRate: sampleRate);
        expect(clean.isSilence, isFalse);
        expect(withBias.isSilence, isFalse);
        expect(withBias.rawFrequency, closeTo(clean.rawFrequency, 0.05));
        expect(withBias.rms, closeTo(clean.rms, 1e-7));
        expect(biased, original);
      });

      test('10 dB SNR tone passes; -10 dB SNR is unpitched', () {
        final tone = bowedTone(length: frameSize * 6, frequency: 1760);
        for (final snr in [10.0, -10.0]) {
          final noise = gaussianNoise(
            tone.length,
            rms: 0.1 * math.pow(10, -snr / 20),
          );
          final mixed = Float32List.fromList([
            for (var i = 0; i < tone.length; i++) tone[i] + noise[i],
          ]);
          final pipeline = TunerDspPipeline(algorithm: algorithm);
          for (
            var offset = 0;
            offset + frameSize <= mixed.length;
            offset += 512
          ) {
            final result = pipeline.process(
              mixed.sublist(offset, offset + frameSize),
              sampleRate: sampleRate,
            );
            expect(result.isSilence, snr < 0);
            if (snr > 0) {
              expect(result.rawFrequency, inInclusiveRange(1700, 1820));
            } else {
              expect(result.rawFrequency, 0);
              expect(result.smoothedFrequency, 0);
            }
          }
        }
      });

      test(
        'low notes and high bowed vibrato pass without gaps or octave slips',
        () {
          // This slice verifies gate transparency, not fine pitch accuracy or
          // vibrato amplitude after smoothing; tool/acoustic_audit.dart measures those.
          for (final rate in [44100, 48000]) {
            for (final frequency in [196.0, 880.0, 1760.0, 3500.0, 4000.0]) {
              for (final vibratoHz in [5.0, 6.0, 7.0]) {
                final pipeline = TunerDspPipeline(algorithm: algorithm);
                final tone = bowedTone(
                  length: rate ~/ 3,
                  sampleRate: rate,
                  frequency: frequency,
                  vibratoCents: 40,
                  vibratoHz: vibratoHz,
                );
                for (
                  var offset = 0;
                  offset + frameSize <= tone.length;
                  offset += 512
                ) {
                  final result = pipeline.process(
                    tone.sublist(offset, offset + frameSize),
                    sampleRate: rate,
                  );
                  final reason =
                      '$rate Hz, f0=$frequency, vibrato=$vibratoHz Hz';
                  expect(result.isSilence, isFalse, reason: reason);
                  expect(
                    result.rawFrequency,
                    inInclusiveRange(
                      frequency * math.pow(2, -50 / 1200),
                      frequency * math.pow(2, 50 / 1200),
                    ),
                    reason: reason,
                  );
                  expect(result.smoothedFrequency.isFinite, isTrue);
                }
              }
            }
          }
        },
      );
    });
  }
}
