/// Stop after a number of rhythm cycles, independently of BPM and gain.
class StopPlayback {
  StopPlayback({
    required this.id,
    this.cycles = defaultCycles,
    this.enabled = true,
  }) {
    if (id < 1 || cycles < 1 || cycles > maxCycles) {
      throw const FormatException('Invalid stop playback effect');
    }
  }

  static const defaultCycles = 16;
  // The original StopPlaybackEffectDialog validates with toIntOrNull.
  static const maxCycles = 2147483647;
  final int id;
  final int cycles;
  final bool enabled;

  StopPlayback copyWith({int? cycles, bool? enabled}) => StopPlayback(
    id: id,
    cycles: cycles ?? this.cycles,
    enabled: enabled ?? this.enabled,
  );

  factory StopPlayback.fromJson(Map<String, dynamic> data) => StopPlayback(
    id: data['id'],
    cycles: data['cycles'],
    enabled: data['enabled'],
  );

  Map<String, Object> toJson() => {
    'id': id,
    'cycles': cycles,
    'enabled': enabled,
  };
}
