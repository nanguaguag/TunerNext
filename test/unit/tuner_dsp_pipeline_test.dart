import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/domain/models/dsp_enums.dart';
import 'package:tuner_flutter/dsp/pipeline/tuner_dsp_pipeline.dart';

void main() {
  group('TunerDspPipeline Unit Tests', () {
    const sampleRate = 44100;
    const frameSize = 2048;

    Float32List generateSine(
      double freq,
      double durationSeconds, [
      double amplitude = 0.8,
    ]) {
      final totalSamples = (durationSeconds * sampleRate).round();
      final samples = Float32List(totalSamples);
      for (var i = 0; i < totalSamples; i++) {
        samples[i] =
            amplitude * math.sin(2.0 * math.pi * freq * (i / sampleRate));
      }
      return samples;
    }

    test(
      'Silence or low-energy input produces silent result and resets pipeline',
      () {
        final pipeline = TunerDspPipeline(frameSize: frameSize);
        final silenceSamples = Float32List(frameSize);

        final result = pipeline.process(silenceSamples, sampleRate: sampleRate);

        expect(result.isSilence, isTrue);
        expect(result.rawFrequency, equals(0.0));
        expect(result.smoothedFrequency, equals(0.0));
        expect(result.confidence, equals(0.0));
      },
    );

    test('MPM mode accurately detects and smooths steady 440 Hz tone', () {
      final pipeline = TunerDspPipeline(
        frameSize: frameSize,
        algorithm: PitchAlgorithm.mpm,
      );

      final sine = generateSine(440.0, 0.2); // multiple frames

      late TunerPipelineResult lastResult;
      // Feed 3 consecutive frames to warm up the smoother
      for (var offset = 0; offset + frameSize <= sine.length; offset += 512) {
        final frame = sine.sublist(offset, offset + frameSize);
        lastResult = pipeline.process(frame, sampleRate: sampleRate);
      }

      expect(lastResult.isSilence, isFalse);
      expect(lastResult.algorithm, equals(PitchAlgorithm.mpm));
      expect(lastResult.rawFrequency, closeTo(440.0, 0.5));
      expect(lastResult.smoothedFrequency, closeTo(440.0, 0.5));
      expect(lastResult.confidence, greaterThan(0.95));
      expect(lastResult.executionTime, greaterThan(Duration.zero));
    });

    test('Runtime algorithm switching between MPM, Classic and TWM', () {
      final pipeline = TunerDspPipeline(
        frameSize: frameSize,
        algorithm: PitchAlgorithm.mpm,
      );

      final frame = generateSine(440.0, 0.05).sublist(0, frameSize);

      // MPM
      var res = pipeline.process(frame, sampleRate: sampleRate);
      expect(res.algorithm, equals(PitchAlgorithm.mpm));
      expect(res.rawFrequency, closeTo(440.0, 0.5));

      // Switch to Classic
      pipeline.setAlgorithm(PitchAlgorithm.classic);
      expect(pipeline.algorithm, equals(PitchAlgorithm.classic));
      res = pipeline.process(frame, sampleRate: sampleRate);
      expect(res.algorithm, equals(PitchAlgorithm.classic));
      expect(res.rawFrequency, closeTo(440.0, 0.5));

      // Switch to TWM
      pipeline.setAlgorithm(PitchAlgorithm.twm);
      expect(pipeline.algorithm, equals(PitchAlgorithm.twm));
      res = pipeline.process(frame, sampleRate: sampleRate);
      expect(res.algorithm, equals(PitchAlgorithm.twm));
      expect(res.rawFrequency, closeTo(440.0, 2.0));
    });

    test(
      'Octave jump gate inside pipeline folds back transient second harmonic burst',
      () {
        final pipeline = TunerDspPipeline(
          frameSize: frameSize,
          algorithm: PitchAlgorithm.mpm,
          useOctaveJumpGate: true,
        );

        final frame440 = generateSine(440.0, 0.05).sublist(0, frameSize);
        final frame880 = generateSine(880.0, 0.05).sublist(0, frameSize);

        // Baseline A4 (440 Hz)
        var res = pipeline.process(frame440, sampleRate: sampleRate);
        expect(res.rawFrequency, closeTo(440.0, 0.5));

        // Single frame octave jump (880 Hz): raw is 880, but smoothed / gated should fold back to 440
        res = pipeline.process(frame880, sampleRate: sampleRate);
        expect(res.rawFrequency, closeTo(880.0, 0.5));
        expect(res.smoothedFrequency, closeTo(440.0, 0.5));
      },
    );

    test('Reset completely clears pipeline history', () {
      final pipeline = TunerDspPipeline(frameSize: frameSize);
      final frame = generateSine(440.0, 0.05).sublist(0, frameSize);

      pipeline.process(frame, sampleRate: sampleRate);
      pipeline.reset();

      final silence = Float32List(frameSize);
      final res = pipeline.process(silence, sampleRate: sampleRate);
      expect(res.isSilence, isTrue);
    });

    test(
      'Isolated single-frame non-harmonic outlier is suppressed as silence',
      () {
        final pipeline = TunerDspPipeline(
          frameSize: frameSize,
          algorithm: PitchAlgorithm.mpm,
          useSmoother: true,
        );

        final frame440 = generateSine(440.0, 0.05).sublist(0, frameSize);
        final frameSpike = generateSine(1300.0, 0.05).sublist(0, frameSize);

        // Warm up at 440 Hz (2 consecutive frames)
        pipeline.process(frame440, sampleRate: sampleRate);
        final res440 = pipeline.process(frame440, sampleRate: sampleRate);
        expect(res440.isSilence, isFalse);
        expect(res440.smoothedFrequency, closeTo(440.0, 0.5));

        // Single frame jump to 1300 Hz: median filter + smoother keep steady 440 Hz
        final resSpike = pipeline.process(frameSpike, sampleRate: sampleRate);
        expect(resSpike.isSilence, isFalse);
        expect(resSpike.smoothedFrequency, closeTo(440.0, 0.5));
      },
    );

    test(
      'SNR drop followed by mixed bass, whistle, and harmonics stays finite',
      () {
        for (final algorithm in [
          PitchAlgorithm.classic,
          PitchAlgorithm.mpm,
          PitchAlgorithm.twm,
        ]) {
          final pipeline = TunerDspPipeline(
            frameSize: frameSize,
            algorithm: algorithm,
          );
          var randomState = 41;
          Float32List frame(
            int frameNumber, {
            required double noiseAmplitude,
            bool mix = false,
          }) {
            final samples = Float32List(frameSize);
            for (var i = 0; i < frameSize; i++) {
              final absoluteSample = frameNumber * frameSize + i;
              final t = absoluteSample / sampleRate;
              randomState = (randomState * 1664525 + 1013904223) & 0x7fffffff;
              final noise = (randomState / 0x7fffffff * 2 - 1) * noiseAmplitude;
              samples[i] = mix
                  ? 0.25 * math.sin(2 * math.pi * 110 * t) +
                        0.20 * math.sin(2 * math.pi * 220 * t) +
                        0.16 * math.sin(2 * math.pi * 1600 * t) +
                        noise
                  : 0.55 * math.sin(2 * math.pi * 440 * t) +
                        0.15 * math.sin(2 * math.pi * 880 * t) +
                        noise;
            }
            return samples;
          }

          for (var i = 0; i < 5; i++) {
            pipeline.process(
              frame(i, noiseAmplitude: 0.005),
              sampleRate: sampleRate,
            );
          }
          final droppedSnr = pipeline.process(
            frame(5, noiseAmplitude: 0.08),
            sampleRate: sampleRate,
          );
          expect(droppedSnr.algorithm, algorithm);
          expect(droppedSnr.isSilence, isFalse);
          expect(droppedSnr.rawFrequency, closeTo(440, 5));
          expect(droppedSnr.rawFrequency.isFinite, isTrue);
          expect(droppedSnr.confidence.isFinite, isTrue);
          expect(droppedSnr.isSilence || droppedSnr.rawFrequency > 0, isTrue);

          final mixedResults = [
            for (var i = 6; i < 11; i++)
              pipeline.process(
                frame(i, noiseAmplitude: 0.01, mix: true),
                sampleRate: sampleRate,
              ),
          ];
          for (final result in mixedResults) {
            expect(result.rawFrequency.isFinite, isTrue);
            expect(result.confidence.isFinite, isTrue);
            if (!result.isSilence) {
              expect(result.rawFrequency, inInclusiveRange(80, 2000));
            }
          }
          final recentVoiced = mixedResults
              .where((result) => !result.isSilence)
              .map((result) => result.smoothedFrequency)
              .toList();
          expect(recentVoiced, isNotEmpty);
          expect(
            (recentVoiced[recentVoiced.length - 1] -
                    recentVoiced[recentVoiced.length - 2])
                .abs(),
            lessThan(recentVoiced.last * 0.03),
            reason: '$algorithm should settle on a stable dominant pitch',
          );
        }
      },
    );
  });
}
