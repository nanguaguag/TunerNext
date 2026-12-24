// Adapted from Metronome Sound, SoundBank and SoundsDataStore (GPL-3.0).
import 'rhythm.dart';

enum SoundSource { builtIn, mute, sine, file }

/// One mapping, independent of note volume and the live volume effects.
class BankSound {
  BankSound._(
    this.source,
    this.vibrationMs,
    this.volume, {
    this.record,
    this.frequency,
    this.seconds,
    this.file,
    this.name,
  }) {
    if (vibrationMs < 0 ||
        vibrationMs > 2147483647 ||
        !volume.isFinite ||
        volume < 0 ||
        volume > 1 ||
        source == SoundSource.builtIn &&
            (record == null || record == Drum.rest) ||
        source == SoundSource.sine &&
            (!validFrequency(frequency) || !validDuration(seconds)) ||
        source == SoundSource.file &&
            (name == null || file == null || !validFile.hasMatch(file!))) {
      throw const FormatException('Invalid bank sound');
    }
  }

  final SoundSource source;
  final int vibrationMs;
  final double volume;
  final Drum? record;
  final double? frequency, seconds;
  final String? file, name;
  static final validFile = RegExp(r'^sample-[0-9]+-[0-9]+\.wav$');
  static bool validFrequency(double? hz) =>
      hz != null && hz >= 20 && hz <= 20000;
  static bool validDuration(double? value) =>
      value != null && value > 0 && value <= 2;

  factory BankSound.initial(Drum slot) => slot == Drum.rest
      ? BankSound._(SoundSource.mute, 0, 1)
      : BankSound._(
          SoundSource.builtIn,
          const [80, 65, 65, 50, 35, 35][slot.index],
          1,
          record: slot,
        );

  BankSound builtIn(Drum drum) =>
      BankSound._(SoundSource.builtIn, vibrationMs, volume, record: drum);
  BankSound mute() => BankSound._(SoundSource.mute, vibrationMs, volume);
  BankSound sine(double hz, double duration) => BankSound._(
    SoundSource.sine,
    vibrationMs,
    volume,
    frequency: hz,
    seconds: duration,
  );
  BankSound imported(String title, String id) =>
      BankSound._(SoundSource.file, vibrationMs, volume, file: id, name: title);
  BankSound adjust({double? volume, int? vibrationMs}) => BankSound._(
    source,
    vibrationMs ?? this.vibrationMs,
    volume ?? this.volume,
    record: record,
    frequency: frequency,
    seconds: seconds,
    file: file,
    name: name,
  );

  Map<String, Object> toJson() => {
    'source': source.name,
    'volume': volume,
    'vibrationMs': vibrationMs,
    if (record != null) 'record': record!.name,
    'frequency': ?frequency,
    'seconds': ?seconds,
    'file': ?file,
    'name': ?name,
  };

  factory BankSound.fromJson(Map<String, dynamic> data) {
    final base = BankSound.initial(Drum.rest).adjust(
      volume: (data['volume'] as num).toDouble(),
      vibrationMs: data['vibrationMs'] as int,
    );
    return switch (SoundSource.values.byName(data['source'])) {
      SoundSource.builtIn => base.builtIn(Drum.values.byName(data['record'])),
      SoundSource.sine => base.sine(
        (data['frequency'] as num).toDouble(),
        (data['seconds'] as num).toDouble(),
      ),
      SoundSource.mute => base,
      SoundSource.file => base.imported(data['name'], data['file']),
    };
  }
}

class SoundBank {
  SoundBank(this.id, this.name, Map<Drum, BankSound> sounds)
    : sounds = Map.unmodifiable(sounds) {
    if (sounds.length != Drum.values.length) {
      throw const FormatException('Incomplete sound bank');
    }
  }
  final int id;
  final String name;
  final Map<Drum, BankSound> sounds;
  BankSound operator [](Drum slot) => sounds[slot]!;
  bool get predefined => id < 0;
  Iterable<String> get files => sounds.values.map((s) => s.file).nonNulls;

  static final percussion = SoundBank(-1, '', {
    for (final slot in Drum.values) slot: BankSound.initial(slot),
  });
  static final sineWaves = SoundBank(-2, '', {
    for (final slot in Drum.values)
      slot: slot == Drum.rest
          ? percussion[slot]
          : percussion[slot].sine(
              const <double>[440, 523, 523, 659, 783, 783][slot.index],
              const <double>[.1, .1, .2, .1, .1, .3][slot.index],
            ),
  });
  static final defaults = List<SoundBank>.unmodifiable([percussion, sineWaves]);

  Map<String, Object> toJson() => {
    'id': id,
    'name': name,
    'sounds': {for (final entry in sounds.entries) entry.key.name: entry.value},
  };
  factory SoundBank.fromJson(Map<String, dynamic> data) =>
      SoundBank(data['id'], data['name'], {
        for (final slot in Drum.values)
          slot: BankSound.fromJson(data['sounds'][slot.name]),
      });
}
