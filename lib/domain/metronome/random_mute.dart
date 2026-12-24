/// User-facing cycle numbers are one-based, like the Metronome dialog.
class RandomMute {
  RandomMute({
    required this.id,
    this.percent = 50,
    this.startCycle = 1,
    this.enabled = true,
  }) {
    if (id < 1 ||
        percent < 0 ||
        percent > 100 ||
        percent % 5 != 0 ||
        startCycle < 1 ||
        startCycle > maxCycle) {
      throw const FormatException('Invalid random mute effect');
    }
  }

  static const maxCycle = 2147483647;
  final int id;
  final int percent;
  final int startCycle;
  final bool enabled;

  RandomMute copyWith({int? percent, int? startCycle, bool? enabled}) =>
      RandomMute(
        id: id,
        percent: percent ?? this.percent,
        startCycle: startCycle ?? this.startCycle,
        enabled: enabled ?? this.enabled,
      );

  factory RandomMute.fromJson(Map<String, dynamic> data) => RandomMute(
    id: data['id'],
    percent: data['percent'],
    startCycle: data['startCycle'],
    enabled: data['enabled'],
  );

  Map<String, Object> toJson() => {
    'id': id,
    'percent': percent,
    'startCycle': startCycle,
    'enabled': enabled,
  };
}
