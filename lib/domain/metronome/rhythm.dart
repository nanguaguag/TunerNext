// Adapted from Metronome (Michael Moessner), GPL-3.0. See docs/metronome_migration.md.
import 'dart:math' as math;

enum Drum {
  bass('a', 'base', .576378),
  snare('c', 'snare', .421362),
  sticks('c_rim', 'sticks', .421362),
  woodblock('ep', 'woodblock_high', .266346),
  claves('gp', 'claves', .11133),
  hihat('hihat', 'hihat', .11133),
  rest('pause', 'mute', .49887);

  const Drum(this.glyph, this.sample, this.center);
  final String glyph;
  final String sample;
  final double center;
  String get asset => 'assets/metronome/sounds/${sample}48_wav.wav';
}

// 60 ticks per quarter represents all nine durations exactly.
enum NoteValue {
  quarter(60),
  eighth(30),
  sixteenth(15);

  const NoteValue(this.ticks);
  final int ticks;
  int ticksFor(Tuplet tuplet) => switch (tuplet) {
    Tuplet.normal => ticks,
    Tuplet.triplet => ticks * 2 ~/ 3,
    Tuplet.quintuplet => ticks * 4 ~/ 5,
  };
}

enum Tuplet {
  normal(1),
  triplet(3),
  quintuplet(5);

  const Tuplet(this.count);
  final int count;
}

class RhythmNote {
  const RhythmNote({
    this.sound = Drum.woodblock,
    this.value = NoteValue.quarter,
    this.tuplet = Tuplet.normal,
    this.volume = 1,
  });
  final Drum sound;
  final NoteValue value;
  final Tuplet tuplet;
  final double volume;
  int get ticks => value.ticksFor(tuplet);

  RhythmNote copyWith({
    Drum? sound,
    NoteValue? value,
    Tuplet? tuplet,
    double? volume,
  }) => RhythmNote(
    sound: sound ?? this.sound,
    value: value ?? this.value,
    tuplet: tuplet ?? this.tuplet,
    volume: volume ?? this.volume,
  );

  Map<String, Object> toJson() => {
    'sound': sound.name,
    'value': value.name,
    'tuplet': tuplet.name,
    'volume': volume,
  };
  factory RhythmNote.fromJson(Map<String, dynamic> item) => RhythmNote(
    sound: Drum.values.byName(item['sound']),
    value: NoteValue.values.byName(item['value']),
    tuplet: Tuplet.values.byName(item['tuplet']),
    volume: (item['volume'] as num).clamp(0, 1).toDouble(),
  );
}

/// All lines start together. A column is a distinct onset, not a time step.
/// Shorter lines wait for the longest one before the next repetition.
class Rhythm {
  Rhythm(List<List<RhythmNote>> notes)
    : lines = List.unmodifiable(
        notes.map((line) => List<RhythmNote>.unmodifiable(line)),
      ) {
    final byTime = <int, List<RhythmNote>>{};
    final times = <List<int>>[];
    var end = 0;
    for (final line in lines) {
      var tick = 0;
      final row = <int>[];
      for (final note in line) {
        row.add(tick);
        (byTime[tick] ??= []).add(note);
        tick += note.ticks;
      }
      times.add(row);
      end = math.max(end, tick);
    }
    length = end;
    ticks = byTime.keys.toList()..sort();
    events = [for (final tick in ticks) byTime[tick]!];
    final index = {for (var i = 0; i < ticks.length; i++) ticks[i]: i};
    columns = [
      for (final row in times) [for (final t in row) index[t]!],
    ];
  }
  factory Rhythm.initial() => Rhythm([
    [const RhythmNote()],
  ]);
  final List<List<RhythmNote>> lines;
  late final int length;
  late final List<int> ticks;
  late final List<List<int>> columns;
  late final List<List<RhythmNote>> events;
}

class Tempo {
  const Tempo({
    this.bpm = 100,
    this.beat = NoteValue.quarter,
    this.beatTuplet = Tuplet.normal,
    this.step = 1,
    this.min = 20,
    this.max = 400,
  });
  static const steps = <double>[.125, .25, .5, 1, 2, 5, 10];
  static const sampleRate = 48000;
  final double bpm, min, max, step;
  final NoteValue beat;
  final Tuplet beatTuplet;
  int get beatTicks => beat.ticksFor(beatTuplet);
  double get framesPerBeat => sampleRate * 60 / bpm;
  double get framesPerTick => framesPerBeat / beatTicks;

  Tempo change({
    double? bpm,
    NoteValue? beat,
    Tuplet? beatTuplet,
    double? step,
    double? min,
    double? max,
  }) {
    final lo = min ?? this.min,
        hi = max ?? this.max,
        increment = step ?? this.step;
    if (!(lo >= 1 && lo <= hi && hi <= 1000 && steps.contains(increment))) {
      throw const FormatException('Invalid tempo range');
    }
    final first = (lo / increment).ceil(), last = (hi / increment).floor();
    final requested = (bpm ?? this.bpm).clamp(lo, hi);
    // Keep the limit even if the entire interval falls between two steps.
    final value = first > last
        ? requested
        : (requested / increment).round().clamp(first, last) * increment;
    return Tempo(
      bpm: value,
      beat: beat ?? this.beat,
      beatTuplet:
          beatTuplet ?? (beat == null ? this.beatTuplet : Tuplet.normal),
      step: increment,
      min: lo,
      max: hi,
    );
  }
}

/// Port of TapInEvaluator. Returns the predicted interval in microseconds.
class TapTempo {
  final _times = <int>[];
  int get count => _times.length;
  // The estimator only keeps 100 samples. A longer auto-start sequence
  // must still start exactly once, even after the history fills up.
  int _total = 0;
  int get total => _total;
  void reset() {
    _times.clear();
    _total = 0;
  }

  bool ignores(int now) =>
      _times.isNotEmpty && now >= _times.last && now - _times.last < 50000;

  int? add(int now, Tempo tempo) {
    if (ignores(now)) return null;
    if (_times.isNotEmpty && now < _times.last) reset();
    if (_times.isNotEmpty) {
      final dt = now - _times.last;
      final prev = count < 2 ? dt : _times.last - _times[count - 2];
      if (dt < (60000 / tempo.max).round() * 700 ||
          dt > (60000 / tempo.min).round() * 1500 ||
          (dt - prev).abs() > .4 * math.min(dt, prev)) {
        reset();
      }
    }
    if (count == 100) _times.removeAt(0);
    _times.add(now);
    _total++;
    if (count < 2) return null;
    var sum = 0, weight = 0;
    for (var i = 0, j = count - 1; i < j; i++, j--) {
      sum += _times[j] - _times[i];
      weight += j - i;
    }
    return sum ~/ weight;
  }
}
