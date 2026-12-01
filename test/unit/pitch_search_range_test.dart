import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/domain/models/dsp_enums.dart';
import 'package:tuner_flutter/dsp/pitch/pitch_search_range.dart';

void main() {
  test('pYIN search floor follows sample rate and half-window lag', () {
    double floor(int sampleRate, int windowSize) =>
        PitchSearchRange.minimumFrequency(
          sampleRate: sampleRate,
          windowSize: windowSize,
          algorithm: PitchAlgorithm.pyin,
          weighting: AcousticWeightingMode.none,
        );

    expect(floor(48000, 2048), closeTo(46.97, 0.01));
    expect(floor(48000, 4096), closeTo(23.46, 0.01));
    expect(floor(44100, 4096), closeTo(21.55, 0.01));
  });

  test('weighted MPM has a shorter available correlation lag', () {
    double floor(AcousticWeightingMode weighting) =>
        PitchSearchRange.minimumFrequency(
          sampleRate: 48000,
          windowSize: 4096,
          algorithm: PitchAlgorithm.mpm,
          weighting: weighting,
        );

    expect(floor(AcousticWeightingMode.none), 16.0);
    expect(floor(AcousticWeightingMode.aWeighting), closeTo(23.45, 0.01));
  });
}
