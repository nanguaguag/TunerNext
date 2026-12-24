import 'dart:math' as math;

import 'rhythm.dart';

/// Remaining cycles until the next change, or until playback stops at the
/// limit. An effect holding its speed indefinitely has no countdown.
typedef SpeedStatus = ({bool atLimit, int? cycles});

class SpeedEffect {
  SpeedEffect({
    required this.id,
    required this.delta,
    required this.limit,
    this.every = 1,
    this.stopAtLimit = false,
    this.enabled = true,
  }) {
    if (id < 1 ||
        !delta.isFinite ||
        !limit.isFinite ||
        every < 1 ||
        every > maxCycles) {
      throw const FormatException('Invalid speed effect');
    }
  }

  static const maxCycles = 2147483647;
  final int id;
  final double delta, limit;
  final int every;
  final bool stopAtLimit, enabled;

  // Use the last reachable step on this side of the limit. Both the mixer
  // and the speed wheel must agree on the exact BPM, including on slowdown.
  double? target(Tempo tempo) {
    final bound = limit.clamp(tempo.min, tempo.max);
    if (delta == 0 || (bound - tempo.bpm) * delta < 0) return null;
    final steps = bound / tempo.step;
    final count = delta > 0 ? steps.floor() : steps.ceil();
    if ((tempo.min / tempo.step).ceil() > (tempo.max / tempo.step).floor()) {
      return bound;
    }
    return tempo.change(bpm: count * tempo.step).bpm;
  }

  Tempo advance(Tempo tempo) {
    final end = target(tempo);
    if (!enabled || end == null || tempo.bpm == end) return tempo;
    final next = tempo.bpm + delta;
    return tempo.change(
      bpm: delta > 0 ? math.min(end, next) : math.max(end, next),
    );
  }

  SpeedEffect copyWith({
    double? delta,
    double? limit,
    int? every,
    bool? stopAtLimit,
    bool? enabled,
  }) => SpeedEffect(
    id: id,
    delta: delta ?? this.delta,
    limit: limit ?? this.limit,
    every: every ?? this.every,
    stopAtLimit: stopAtLimit ?? this.stopAtLimit,
    enabled: enabled ?? this.enabled,
  );

  factory SpeedEffect.fromJson(Map<String, dynamic> data) => SpeedEffect(
    id: data['id'],
    delta: (data['delta'] as num).toDouble(),
    limit: (data['limit'] as num).toDouble(),
    every: data['every'],
    stopAtLimit: data['stopAtLimit'],
    enabled: data['enabled'],
  );

  Map<String, Object> toJson() => {
    'id': id,
    'delta': delta,
    'limit': limit,
    'every': every,
    'stopAtLimit': stopAtLimit,
    'enabled': enabled,
  };
}
