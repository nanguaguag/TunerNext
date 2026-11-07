import 'dart:io';
import 'dart:math' as math;

import 'package:tuner_flutter/domain/models/dsp_enums.dart';
import 'package:tuner_flutter/dsp/pipeline/tuner_dsp_pipeline.dart';
import '../test/support/acoustic_signals.dart';

/// Reproducible characterization, not an assertion that all DSP issues are fixed.
/// Run: dart run tool/acoustic_audit.dart
void main() {
  const sampleRate = 44100;
  const size = 2048;
  const stride = 512;
  stdout.writeln(
    'algorithm,f0,vibrato_cents,voiced,total,raw_p95_cents,smoothed_p95_cents,mean_frame_ms',
  );
  for (final algorithm in [
    PitchAlgorithm.mpm,
    PitchAlgorithm.classic,
    PitchAlgorithm.twm,
  ]) {
    for (final frequency in [196.0, 880.0, 1760.0, 2500.0, 3500.0, 4000.0]) {
      for (final vibrato in [0.0, 40.0]) {
        final samples = bowedTone(
          length: sampleRate,
          frequency: frequency,
          vibratoCents: vibrato,
        );
        final pipeline = TunerDspPipeline(algorithm: algorithm);
        final rawErrors = <double>[];
        final smoothedErrors = <double>[];
        var total = 0;
        var elapsedMicros = 0;
        for (
          var offset = 0;
          offset + size <= samples.length;
          offset += stride
        ) {
          total++;
          final result = pipeline.process(
            samples.sublist(offset, offset + size),
            sampleRate: sampleRate,
            hopSize: stride,
          );
          elapsedMicros += result.executionTime.inMicroseconds;
          if (result.isSilence) continue;
          // A frame estimates pitch near its center, not its beginning/end.
          final time = (offset + (size - 1) / 2) / sampleRate;
          final expectedCents = vibrato * math.sin(2 * math.pi * 6 * time);
          double error(double f) =>
              (1200 * math.log(f / frequency) / math.ln2 - expectedCents).abs();
          rawErrors.add(error(result.rawFrequency));
          smoothedErrors.add(error(result.smoothedFrequency));
        }
        double p95(List<double> values) {
          if (values.isEmpty) return double.nan;
          values.sort();
          return values[((values.length - 1) * 0.95).ceil()];
        }

        stdout.writeln(
          '$algorithm,$frequency,$vibrato,${rawErrors.length},$total,'
          '${p95(rawErrors).toStringAsFixed(3)},'
          '${p95(smoothedErrors).toStringAsFixed(3)},'
          '${(elapsedMicros / total / 1000).toStringAsFixed(3)}',
        );
      }
    }
  }
}
