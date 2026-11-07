import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/domain/models/dsp_enums.dart';
import 'package:tuner_flutter/dsp/pipeline/tuner_dsp_pipeline.dart';

import '../support/acoustic_signals.dart';
import '../support/pitch_metrics.dart';

void main() {
  for (final hz in [5.0, 6.0, 7.0]) {
    test('3500 Hz/$hz Hz vibrato retains amplitude with low added lag', () {
      const rate = 44100, size = 2048, hop = 512;
      final samples = bowedTone(
        length: rate * 2,
        frequency: 3500,
        vibratoCents: 40,
        vibratoHz: hz,
      );
      final pipeline = TunerDspPipeline(algorithm: PitchAlgorithm.twm);
      final times = <double>[],
          raw = <double>[],
          smoothed = <double>[],
          errors = <double>[];
      for (var offset = 0; offset + size <= samples.length; offset += hop) {
        final result = pipeline.process(
          samples.sublist(offset, offset + size),
          sampleRate: rate,
        );
        expect(result.isSilence, isFalse);
        final time = (offset + (size - 1) / 2) / rate;
        if (time < 0.25) continue;
        times.add(time);
        raw.add(centsOf(result.rawFrequency, 3500));
        smoothed.add(centsOf(result.smoothedFrequency, 3500));
        errors.add(
          (smoothed.last - 40 * math.sin(2 * math.pi * hz * time)).abs(),
        );
      }
      final a = sinusoidalResponse(times, raw, hz),
          b = sinusoidalResponse(times, smoothed, hz);
      expect(b.amplitude / a.amplitude, inInclusiveRange(0.9, 1.1));
      final lag = (a.phase - b.phase) / (2 * math.pi * hz);
      expect(lag.abs(), lessThan(0.008));
      expect(percentile95(errors), lessThan(8));
    });
  }
}
