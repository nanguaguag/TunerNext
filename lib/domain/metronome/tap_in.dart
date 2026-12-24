/// Settings only. Each tap surface tracks its own transient sequence.
class TapIn {
  TapIn({required this.id, this.autoStart = false, this.taps = 3}) {
    if (id < 1 || taps < 1 || taps > maxTaps) {
      throw const FormatException('Invalid tap-in settings');
    }
  }

  static const maxTaps = 2147483647;
  final int id, taps;
  final bool autoStart;

  factory TapIn.fromJson(Map<String, dynamic> data) =>
      TapIn(id: data['id'], autoStart: data['autoStart'], taps: data['taps']);

  Map<String, Object> toJson() => {
    'id': id,
    'autoStart': autoStart,
    'taps': taps,
  };
}
