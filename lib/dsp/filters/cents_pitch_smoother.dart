import 'dart:math' as math;

/// Causal pitch smoothing in cents, driven by audio hop time, not wall time.
/// An adaptive first-order low-pass follows continuous motion while smoothing
/// stationary jitter. Large isolated innovations wait for time confirmation.
class CentsPitchSmoother {
  CentsPitchSmoother({
    this.order = 3,
    this.outlierCents = 165,
    this.confirmationSeconds = 0.02,
    this.minCandidateCount = 2,
    this.velocityTimeConstantSeconds = 0.02,
    this.motionScaleCentsPerSecond = 120,
  }) {
    if (order < 1 ||
        minCandidateCount < 1 ||
        !outlierCents.isFinite ||
        outlierCents <= 0 ||
        !confirmationSeconds.isFinite ||
        confirmationSeconds < 0 ||
        !velocityTimeConstantSeconds.isFinite ||
        velocityTimeConstantSeconds <= 0 ||
        !motionScaleCentsPerSecond.isFinite ||
        motionScaleCentsPerSecond <= 0) {
      throw ArgumentError(
        'Pitch smoothing requires finite positive physical parameters and order >= 1.',
      );
    }
  }

  /// Existing smoothing setting: each order above 1 adds 10 ms of stationary
  /// time constant. The physical bandwidth stays the same across sample rates.
  final int order;

  /// Symmetric log-pitch limit, close to the previous 10% frequency threshold.
  final double outlierCents;

  /// A new large jump must persist for 20 ms after the first observation.
  final double confirmationSeconds;

  /// Minimum consecutive consistent outlier observations required before jumping.
  final int minCandidateCount;

  /// Low-pass time constant of the signed pitch velocity estimate.
  final double velocityTimeConstantSeconds;

  /// Continuous speed at which the stationary smoothing time constant halves.
  final double motionScaleCentsPerSecond;

  double? _lastCents;
  double? _smoothedCents;
  double _velocity = 0;
  double? _candidate;
  double _candidateTime = 0;
  int _candidateCount = 0;

  double get frequency => _smoothedCents == null
      ? 0.0
      : 440.0 * math.pow(2, _smoothedCents! / 1200);

  double filter(
    double frequency, {
    required double elapsedSeconds,
    bool rejectOutliers = true,
    bool smooth = true,
    double? observationFrequency,
  }) {
    if (!frequency.isFinite ||
        frequency <= 0 ||
        !elapsedSeconds.isFinite ||
        elapsedSeconds <= 0) {
      reset();
      return 0;
    }
    final cents = 1200 * math.log(frequency / 440) / math.ln2;
    // Candidate persistence is measured from detector observations, before
    // median/octave suppression, so serial guards do not each add a delay.
    final observation = observationFrequency ?? frequency;
    if (!observation.isFinite || observation <= 0) {
      reset();
      return 0;
    }
    final observedCents = 1200 * math.log(observation / 440) / math.ln2;
    if (_lastCents == null) {
      _lastCents = _smoothedCents = cents;
      return frequency;
    }

    if (rejectOutliers && (observedCents - _lastCents!).abs() > outlierCents) {
      if (_candidate != null &&
          (observedCents - _candidate!).abs() <= outlierCents) {
        _candidateTime += elapsedSeconds;
        _candidateCount++;
      } else {
        _candidate = observedCents;
        _candidateTime = 0;
        _candidateCount = 1;
      }
      if (_candidateTime < confirmationSeconds ||
          _candidateCount < minCandidateCount) {
        return this.frequency;
      }
      // Confirmed new segment: never average the old and new notes together.
      _lastCents = _smoothedCents = observedCents;
      _velocity = 0;
      _clearCandidate();
      return observation;
    }
    _clearCandidate();

    // If the raw detector observation is already continuous with _lastCents
    // (e.g. a transient octave spike ended), do not let a lagged upstream
    // gate hold-value pull _smoothedCents toward the rejected octave.
    final effectiveCents =
        observationFrequency != null &&
            (cents - _lastCents!).abs() > outlierCents
        ? observedCents
        : cents;

    final instantaneousVelocity =
        (effectiveCents - _lastCents!) / elapsedSeconds;
    final velocityAlpha =
        1 - math.exp(-elapsedSeconds / velocityTimeConstantSeconds);
    _velocity += velocityAlpha * (instantaneousVelocity - _velocity);
    _lastCents = effectiveCents;
    final stationaryTau = math.max(0, order - 1) * 0.01;
    final tau =
        stationaryTau / (1 + _velocity.abs() / motionScaleCentsPerSecond);
    final alpha = !smooth || tau <= 0
        ? 1.0
        : 1 - math.exp(-elapsedSeconds / tau);
    _smoothedCents =
        _smoothedCents! + alpha * (effectiveCents - _smoothedCents!);
    return this.frequency;
  }

  void _clearCandidate() {
    _candidate = null;
    _candidateTime = 0;
    _candidateCount = 0;
  }

  void reset() {
    _lastCents = null;
    _smoothedCents = null;
    _velocity = 0;
    _clearCandidate();
  }
}
