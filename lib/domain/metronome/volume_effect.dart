/// Linear gain applied to the mix, independent of each note's stored volume.
class VolumeEffect {
  VolumeEffect({required this.id, this.volume = 1, this.enabled = true}) {
    if (id < 1 || !volume.isFinite || volume < 0 || volume > 1) {
      throw const FormatException('Invalid volume effect');
    }
  }

  final int id;
  final double volume;
  final bool enabled;

  static double scaling(Iterable<VolumeEffect> effects) => effects
      .where((effect) => effect.enabled)
      .fold<double>(1, (gain, effect) => gain * effect.volume);

  VolumeEffect copyWith({double? volume, bool? enabled}) => VolumeEffect(
    id: id,
    volume: volume ?? this.volume,
    enabled: enabled ?? this.enabled,
  );

  factory VolumeEffect.fromJson(Map<String, dynamic> data) => VolumeEffect(
    id: data['id'],
    volume: (data['volume'] as num).toDouble(),
    enabled: data['enabled'],
  );

  Map<String, Object> toJson() => {
    'id': id,
    'volume': volume,
    'enabled': enabled,
  };
}
