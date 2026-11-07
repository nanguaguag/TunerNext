import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/dsp/filters/cents_pitch_smoother.dart';
import 'package:tuner_flutter/dsp/filters/pitch_temporal_filter.dart';

import '../support/pitch_metrics.dart';

double atCents(double base, double cents) => base * math.pow(2, cents / 1200);

void main() {
  test(
    'filter is invariant to base frequency and suppresses stationary jitter',
    () {
      final low = CentsPitchSmoother(), high = CentsPitchSmoother();
      final random = math.Random(73);
      var inputEnergy = 0.0, outputEnergy = 0.0;
      for (var i = 0; i < 600; i++) {
        final error = (random.nextDouble() * 2 - 1) * 2;
        final a = low.filter(atCents(110, error), elapsedSeconds: 0.01);
        final b = high.filter(atCents(3500, error), elapsedSeconds: 0.01);
        expect(centsOf(a, 110), closeTo(centsOf(b, 3500), 1e-8));
        if (i > 100) {
          inputEnergy += error * error;
          outputEnergy += math.pow(centsOf(b, 3500), 2);
        }
      }
      expect(math.sqrt(outputEnergy / inputEnergy), lessThan(0.8));
    },
  );

  for (final dt in [0.005, 0.01, 0.02]) {
    for (final hz in [5.0, 6.0, 7.0]) {
      test('audio step $dt seconds preserves $hz Hz cents vibrato', () {
        final smoother = CentsPitchSmoother();
        final times = <double>[], values = <double>[];
        for (var i = 0; i * dt < 2; i++) {
          final t = i * dt;
          final f = atCents(3500, 40 * math.sin(2 * math.pi * hz * t));
          final output = smoother.filter(f, elapsedSeconds: dt);
          if (t > 0.25) {
            times.add(t);
            values.add(centsOf(output, 3500));
          }
        }
        final response = sinusoidalResponse(times, values, hz);
        expect(response.amplitude / 40, inInclusiveRange(0.9, 1.1));
        expect((response.phase / (2 * math.pi * hz)).abs(), lessThan(0.008));
      });
    }
  }

  test(
    'isolated octave spike is rejected and a sustained transition confirms in audio time',
    () {
      for (final dt in [0.005, 0.01, 0.02]) {
        final smoother = CentsPitchSmoother();
        smoother.filter(440, elapsedSeconds: dt);
        expect(smoother.filter(880, elapsedSeconds: dt), closeTo(440, 1e-8));
        expect(smoother.filter(440, elapsedSeconds: dt), closeTo(440, 1e-8));
        var output = 440.0;
        var elapsed = 0.0;
        for (var i = 0; output < 800 && i < 10; i++) {
          output = smoother.filter(880, elapsedSeconds: dt);
          if (i > 0) elapsed += dt;
        }
        expect(output, 880);
        expect(elapsed, inInclusiveRange(0.02, 0.02 + dt + 1e-9));
      }
    },
  );

  test(
    'silence and invalid data reset pitch, bypass and order one preserve valid values',
    () {
      final smoother = CentsPitchSmoother();
      for (final invalid in [0.0, -1.0, double.nan, double.infinity]) {
        smoother.filter(440, elapsedSeconds: 0.01);
        expect(smoother.filter(invalid, elapsedSeconds: 0.01), 0);
        expect(smoother.filter(3500, elapsedSeconds: 0.01), 3500);
      }
      expect(smoother.filter(440, elapsedSeconds: 0), 0);
      expect(
        smoother.filter(
          880,
          elapsedSeconds: 0.01,
          rejectOutliers: false,
          smooth: false,
        ),
        880,
      );
      final bypass = CentsPitchSmoother(order: 1);
      bypass.filter(440, elapsedSeconds: 0.01);
      expect(bypass.filter(442, elapsedSeconds: 0.01), closeTo(442, 1e-8));
    },
  );

  test(
    'selective median passes motion but suppresses a large single-frame impulse',
    () {
      final median = PitchMedianFilter();
      for (final f in [440.0, 442.0, 440.0, 438.0, 440.0]) {
        expect(median.filter(f, bypassContinuousMotion: true), f);
      }
      expect(median.filter(1760, bypassContinuousMotion: true), 440);
      expect(median.filter(440, bypassContinuousMotion: true), 440);
    },
  );
}
