import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/domain/models/dsp_enums.dart';
import 'package:tuner_flutter/dsp/pipeline/tuner_dsp_pipeline.dart';
import 'package:tuner_flutter/dsp/pitch/two_way_mismatch.dart';

import '../support/acoustic_signals.dart';
import '../support/pitch_metrics.dart';

void main() {
  test(
    'changing bow harmonic strength cannot alternate fundamental and octave',
    () {
      const rate = 44100, size = 2048, hop = 1024;
      final samples = bowedTone(
        length: rate * 2,
        frequency: 3500,
        vibratoCents: 40,
        harmonicEnvelope: (time) => [
          0.08,
          0.4 + 0.35 * math.sin(2 * math.pi * 2 * time),
          0.2,
        ],
      );
      final pipeline = TunerDspPipeline(frequencyMax: 4200);
      final errors = <double>[];
      for (var offset = 0; offset + size <= samples.length; offset += hop) {
        final result = pipeline.process(
          samples.sublist(offset, offset + size),
          sampleRate: rate,
          hopSize: hop,
        );
        expect(result.isSilence, isFalse);
        expect(result.rawFrequency, inInclusiveRange(3300, 3700));
        final time = (offset + (size - 1) / 2) / rate;
        errors.add(
          (centsOf(result.rawFrequency, 3500) - vibratoCentsAt(time, 40, 6))
              .abs(),
        );
      }
      expect(percentile95(errors), lessThan(3));
    },
  );

  test('even-only evidence cannot prove an invented lower octave', () {
    final result = TwoWayMismatchDetector.findPitchFromPeaks(
      [const SpectralPeak(1760, 0.8), const SpectralPeak(3520, 0.2)],
      initialCandidates: [880],
    );
    expect(result.frequency, closeTo(1760, 0.01));
  });

  test('400 Hz crossover preserves adjacent held pitches without a step', () {
    for (final f in [390.0, 395.0, 400.0, 405.0, 410.0]) {
      final pipeline = TunerDspPipeline();
      final sample = bowedTone(length: 2048, frequency: f, harmonics: [1]);
      final result = pipeline.process(sample, sampleRate: 44100);
      expect(result.isSilence, isFalse);
      expect(centsOf(result.rawFrequency, f).abs(), lessThan(1));
    }
  });

  test(
    'time bypass is available and low-octave evidence corrects harmonics',
    () {
      final input = bowedTone(
        length: 2048,
        frequency: 330,
        harmonics: [0.1, 0.8, 0.01],
      );
      final pureTime = TunerDspPipeline(
        useSpectralRefinement: false,
      ).process(input, sampleRate: 44100);
      final refined = TunerDspPipeline().process(input, sampleRate: 44100);
      expect(pureTime.rawFrequency, inInclusiveRange(650, 670));
      expect(centsOf(refined.rawFrequency, 330).abs(), lessThan(1));
    },
  );

  for (final rate in [44100, 48000]) {
    for (final vibrato in [5.0, 7.0]) {
      test(
        '$rate Hz default overlap follows $vibrato Hz vibrato with finite output',
        () {
          const size = 2048, hop = 1024;
          final samples = bowedTone(
            length: rate,
            sampleRate: rate,
            frequency: 4000,
            vibratoCents: 40,
            vibratoHz: vibrato,
          );
          final pipeline = TunerDspPipeline(frequencyMax: 4200);
          final errors = <double>[];
          for (var offset = 0; offset + size <= samples.length; offset += hop) {
            final result = pipeline.process(
              samples.sublist(offset, offset + size),
              sampleRate: rate,
              hopSize: hop,
            );
            expect(result.isSilence, isFalse);
            expect(result.rawFrequency, inInclusiveRange(3800, 4200));
            expect(result.smoothedFrequency, inInclusiveRange(3800, 4200));
            final time = (offset + (size - 1) / 2) / rate;
            errors.add(
              (centsOf(result.rawFrequency, 4000) -
                      vibratoCentsAt(time, 40, vibrato))
                  .abs(),
            );
          }
          expect(percentile95(errors), lessThan(3));
        },
      );
    }
  }

  test(
    'TWM distinguishes a missing fundamental from an absent subharmonic',
    () {
      final missing = TwoWayMismatchDetector.findPitchFromPeaks([
        const SpectralPeak(1760, 0.6),
        const SpectralPeak(2640, 0.3),
      ]);
      expect(missing.frequency, closeTo(880, 0.01));
      final pure = TwoWayMismatchDetector.findPitchFromPeaks([
        const SpectralPeak(1760, 0.6),
      ]);
      expect(pure.frequency, 1760);
    },
  );

  for (final f in [880.0, 1760.0, 3500.0, 4000.0]) {
    for (final missing in [false, true]) {
      test(
        'TWM $f Hz ${missing ? "missing" : "weak"} fundamental uses above-range harmonics',
        () {
          final detector = TwoWayMismatchDetector();
          final samples = bowedTone(
            length: 2048,
            frequency: f,
            harmonics: missing ? [0, 0.6, 0.3] : [0.01, 0.8, 0.2],
          );
          final result = detector.detectPitch(
            samples: samples,
            sampleRate: 44100,
            frequencyMin: 40,
            frequencyMax: 4200,
          );
          expect(result.isSilence, isFalse);
          expect(centsOf(result.frequency, f).abs(), lessThan(2));
        },
      );
    }
  }

  for (final algorithm in [
    PitchAlgorithm.mpm,
    PitchAlgorithm.classic,
    PitchAlgorithm.hybridJacobsen,
    PitchAlgorithm.pyin,
    PitchAlgorithm.twm,
  ]) {
    test(
      '$algorithm high strong-harmonic vibrato has no octave errors and P95 < 3 cents',
      () {
        const rate = 44100, size = 2048, hop = 512;
        for (final frequency in [880.0, 1760.0, 3500.0, 4000.0]) {
          for (final harmonics in [
            [0.1, 0.8, 0.01],
            [0.0, 0.6, 0.3],
            [0.01, 0.8, 0.2],
          ]) {
            final samples = bowedTone(
              length: rate,
              frequency: frequency,
              harmonics: harmonics,
              vibratoCents: 40,
            );
            final pipeline = TunerDspPipeline(
              algorithm: algorithm,
              frequencyMax: 4200,
            );
            final errors = <double>[];
            for (
              var offset = 0;
              offset + size <= samples.length;
              offset += hop
            ) {
              final result = pipeline.process(
                samples.sublist(offset, offset + size),
                sampleRate: rate,
                hopSize: hop,
              );
              expect(
                result.isSilence,
                isFalse,
                reason: '$frequency $harmonics',
              );
              final time = (offset + (size - 1) / 2) / rate;
              // Use the same analytic phase-integrated vibrato as the generator.
              final expected = vibratoCentsAt(time, 40, 6);
              errors.add(
                (centsOf(result.rawFrequency, frequency) - expected).abs(),
              );
            }
            expect(
              percentile95(errors),
              lessThan(3),
              reason: '$frequency $harmonics',
            );
          }
        }
      },
    );
  }
}
