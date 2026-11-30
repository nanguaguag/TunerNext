import 'dart:math' as math;

import '../filters/acoustic_weighting.dart';
import 'harmonics.dart';

/// Computes Kotlin-compatible pairwise logarithmic inharmonicity between two partials:
/// $f = f_1 \cdot h^{\text{inharmonicity} + 1} \implies \text{inharmonicity} = \frac{\ln(f_1 / f_2)}{\ln(h_1 / h_2)} - 1$.
///
/// 1:1 parity with Kotlin `de.moekadu.tuner.notedetection.computeInharmonicity`.
double computePairwiseLogInharmonicity({
  required double frequency1,
  required int harmonicNumber1,
  required double frequency2,
  required int harmonicNumber2,
}) {
  if (frequency1 <= 0 ||
      frequency2 <= 0 ||
      harmonicNumber1 <= 0 ||
      harmonicNumber2 <= 0 ||
      harmonicNumber1 == harmonicNumber2) {
    return 0.0;
  }
  final fRatio = harmonicNumber1 > harmonicNumber2
      ? frequency1 / frequency2
      : frequency2 / frequency1;
  final hRatio = harmonicNumber1 > harmonicNumber2
      ? harmonicNumber1 / harmonicNumber2
      : harmonicNumber2 / harmonicNumber1;
  return math.log(fRatio) / math.log(hRatio) - 1.0;
}

/// Estimates string stiffness / inharmonicity from detected spectral [Harmonics].
///
/// Supports both:
/// 1. Kotlin `InharmonicityDetector` weighted logarithmic inharmonicity metric
///    ([computeInharmonicity]).
/// 2. Weighted linear regression under the physical Fletcher dispersion model
///    $f_n = n f_0 \sqrt{1 + B n^2} \implies (f_n / n)^2 = f_0^2 + (f_0^2 B) n^2$
///    ([computeStiffnessFactorB]), compatible directly with `TwoWayMismatchDetector.inharmonicity`.
class InharmonicityDetector {
  InharmonicityDetector({this.maxNumHarmonics = 8}) {
    if (maxNumHarmonics < 2) {
      throw ArgumentError.value(
        maxNumHarmonics,
        'maxNumHarmonics',
        'Must be >= 2 to compare at least two harmonics.',
      );
    }
  }

  /// Maximum number of loudest harmonics retained for regression.
  final int maxNumHarmonics;

  /// Selects up to [maxNumHarmonics] harmonics sorted by descending spectral energy.
  List<Harmonic> extractAndSortHarmonicsWithHighestAmplitude(
    Harmonics harmonics,
  ) {
    if (harmonics.isEmpty) return const [];
    final copy = harmonics.items.toList(growable: false)
      ..sort(
        (a, b) =>
            b.spectrumAmplitudeSquared.compareTo(a.spectrumAmplitudeSquared),
      );
    if (copy.length <= maxNumHarmonics) return copy;
    return copy.sublist(0, maxNumHarmonics);
  }

  /// Computes amplitude-weighted average logarithmic inharmonicity (1:1 Kotlin parity).
  double computeInharmonicity(
    Harmonics harmonics, {
    AcousticWeighting? weighting,
  }) {
    final top = extractAndSortHarmonicsWithHighestAmplitude(harmonics);
    if (top.length < 2) return 0.0;

    final wFn = weighting ?? AcousticZeroWeighting();
    var prev = top[0];
    var wPrev = wFn.applyToAmplitude(
      math.sqrt(math.max(0.0, prev.spectrumAmplitudeSquared)),
      prev.frequency,
    );

    var weightedSum = 0.0;
    var weightSum = 0.0;
    for (var i = 1; i < top.length; i++) {
      final curr = top[i];
      final wCurr = wFn.applyToAmplitude(
        math.sqrt(math.max(0.0, curr.spectrumAmplitudeSquared)),
        curr.frequency,
      );
      final pairWeight = math.max(0.0, wPrev * wCurr);
      if (pairWeight > 0 && curr.harmonicNumber != prev.harmonicNumber) {
        final inh = computePairwiseLogInharmonicity(
          frequency1: prev.frequency,
          harmonicNumber1: prev.harmonicNumber,
          frequency2: curr.frequency,
          harmonicNumber2: curr.harmonicNumber,
        );
        weightedSum += pairWeight * inh;
        weightSum += pairWeight;
      }
      prev = curr;
      wPrev = wCurr;
    }

    if (weightSum <= 0) return 0.0;
    return weightedSum / weightSum;
  }

  /// Estimates Fletcher dispersion stiffness coefficient $B \ge 0$ via weighted
  /// linear regression of $y_k = (f_k / n_k)^2$ on $x_k = n_k^2$:
  /// $$y_k = f_0^2 + (f_0^2 B) x_k \implies B = \max\!\left(0,\ \frac{\text{slope}}{\text{intercept}}\right).$$
  double computeStiffnessFactorB(
    Harmonics harmonics, {
    AcousticWeighting? weighting,
  }) {
    final top = extractAndSortHarmonicsWithHighestAmplitude(harmonics);
    if (top.length < 2) return 0.0;

    final distinctNums = top.map((h) => h.harmonicNumber).toSet();
    if (distinctNums.length < 2) return 0.0;

    final wFn = weighting ?? AcousticZeroWeighting();
    var sumW = 0.0;
    var sumWx = 0.0;
    var sumWy = 0.0;

    for (final h in top) {
      if (h.harmonicNumber <= 0 || h.frequency <= 0) continue;
      final amp = math.sqrt(math.max(0.0, h.spectrumAmplitudeSquared));
      final w = math.max(0.0, wFn.applyToAmplitude(amp, h.frequency));
      if (w <= 0) continue;
      final n = h.harmonicNumber.toDouble();
      final x = n * n;
      final fnOverN = h.frequency / n;
      final y = fnOverN * fnOverN;
      sumW += w;
      sumWx += w * x;
      sumWy += w * y;
    }

    if (sumW <= 0) return 0.0;
    final meanX = sumWx / sumW;
    final meanY = sumWy / sumW;

    var sxx = 0.0;
    var sxy = 0.0;
    for (final h in top) {
      if (h.harmonicNumber <= 0 || h.frequency <= 0) continue;
      final amp = math.sqrt(math.max(0.0, h.spectrumAmplitudeSquared));
      final w = math.max(0.0, wFn.applyToAmplitude(amp, h.frequency));
      if (w <= 0) continue;
      final n = h.harmonicNumber.toDouble();
      final dx = n * n - meanX;
      final fnOverN = h.frequency / n;
      final dy = fnOverN * fnOverN - meanY;
      sxx += w * dx * dx;
      sxy += w * dx * dy;
    }

    if (sxx <= 1e-12) return 0.0;
    final slope = sxy / sxx;
    final intercept = meanY - slope * meanX;
    if (intercept <= 1e-9 || !slope.isFinite || !intercept.isFinite) {
      return 0.0;
    }
    return math.max(0.0, (slope / intercept).clamp(0.0, 0.05));
  }
}
