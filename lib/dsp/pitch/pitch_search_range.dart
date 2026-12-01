import 'dart:math' as math;

import '../../core/constants/acoustic_constants.dart';
import '../../domain/models/dsp_enums.dart';

/// Frequency floor imposed by the available lag search and periodicity gate.
///
/// This is a necessary search limit, not a guarantee that noisy or inharmonic
/// audio at that frequency will be accepted by the confidence gates.
class PitchSearchRange {
  PitchSearchRange._();

  static double minimumFrequency({
    required int sampleRate,
    required int windowSize,
    required PitchAlgorithm algorithm,
    required AcousticWeightingMode weighting,
  }) {
    if (sampleRate <= 0 || windowSize <= 0) {
      throw ArgumentError('Sample rate and window size must be positive');
    }

    final maxLag = switch (algorithm) {
      PitchAlgorithm.pyin => windowSize / 2 - 2,
      PitchAlgorithm.mpm =>
        (weighting == AcousticWeightingMode.none ? 0.75 : 0.5) * windowSize - 1,
      _ => 0.8 * windowSize,
    };
    return math.max(
      AcousticConstants.defaultFrequencyMin,
      sampleRate / math.max(1, maxLag),
    );
  }
}
