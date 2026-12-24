/// The original player publishes time in 100 ms steps, independently of BPM.
typedef PracticeReading = ({int tenths, int bars, int beats});

const emptyReading = (tenths: 0, bars: 0, beats: 0);

class StopwatchEffect {
  StopwatchEffect({
    required this.id,
    this.countTime = true,
    this.periodMillis = 1000,
    this.countBars = false,
    this.countBeats = false,
    this.enabled = true,
  }) {
    if (id < 1 ||
        periodMillis < 100 ||
        periodMillis > 1000 ||
        periodMillis % 100 != 0) {
      throw const FormatException('Invalid stopwatch settings');
    }
  }

  final int id, periodMillis;
  final bool countTime, countBars, countBeats, enabled;

  double seconds(PracticeReading reading) {
    final step = periodMillis ~/ 100;
    return (reading.tenths ~/ step * step) / 10;
  }

  StopwatchEffect copyWith({
    bool? countTime,
    int? periodMillis,
    bool? countBars,
    bool? countBeats,
    bool? enabled,
  }) => StopwatchEffect(
    id: id,
    countTime: countTime ?? this.countTime,
    periodMillis: periodMillis ?? this.periodMillis,
    countBars: countBars ?? this.countBars,
    countBeats: countBeats ?? this.countBeats,
    enabled: enabled ?? this.enabled,
  );

  factory StopwatchEffect.fromJson(Map<String, dynamic> data) =>
      StopwatchEffect(
        id: data['id'],
        countTime: data['countTime'],
        periodMillis: data['periodMillis'],
        countBars: data['countBars'],
        countBeats: data['countBeats'],
        enabled: data['enabled'],
      );

  Map<String, Object> toJson() => {
    'id': id,
    'countTime': countTime,
    'periodMillis': periodMillis,
    'countBars': countBars,
    'countBeats': countBeats,
    'enabled': enabled,
  };
}
