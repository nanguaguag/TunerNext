import 'package:equatable/equatable.dart';

/// Diatonic base note names.
enum BaseNote { c, d, e, f, g, a, b }

/// Accidentals / note modifiers supporting standard and microtonal arrow notations.
///
/// Indices `0..4` (`none`, `sharp`, `flat`, `doubleSharp`, `doubleFlat`) are
/// preserved verbatim for `SharedPreferences` compatibility.
enum NoteModifier {
  none(0, 0, '', 'None'),
  sharp(1, 0, '♯', 'Sharp'),
  flat(-1, 0, '♭', 'Flat'),
  doubleSharp(2, 0, '𝄪', 'SharpSharp'),
  doubleFlat(-2, 0, '𝄫', 'FlatFlat'),
  flatFlatFlat(-3, 0, '♭♭♭', 'FlatFlatFlat'),
  sharpSharpSharp(3, 0, '♯♯♯', 'SharpSharpSharp'),
  flatFlatFlatDownDownDown(-3, -3, '↓↓↓♭♭♭', 'FlatFlatFlatDownDownDown'),
  flatFlatFlatDownDown(-3, -2, '↓↓♭♭♭', 'FlatFlatFlatDownDown'),
  flatFlatFlatDown(-3, -1, '↓♭♭♭', 'FlatFlatFlatDown'),
  flatFlatFlatUp(-3, 1, '↑♭♭♭', 'FlatFlatFlatUp'),
  flatFlatFlatUpUp(-3, 2, '↑↑♭♭♭', 'FlatFlatFlatUpUp'),
  flatFlatFlatUpUpUp(-3, 3, '↑↑↑♭♭♭', 'FlatFlatFlatUpUpUp'),
  flatFlatDownDownDown(-2, -3, '↓↓↓𝄫', 'FlatFlatDownDownDown'),
  flatFlatDownDown(-2, -2, '↓↓𝄫', 'FlatFlatDownDown'),
  flatFlatDown(-2, -1, '↓𝄫', 'FlatFlatDown'),
  flatFlatUp(-2, 1, '↑𝄫', 'FlatFlatUp'),
  flatFlatUpUp(-2, 2, '↑↑𝄫', 'FlatFlatUpUp'),
  flatFlatUpUpUp(-2, 3, '↑↑↑𝄫', 'FlatFlatUpUpUp'),
  flatDownDownDown(-1, -3, '↓↓↓♭', 'FlatDownDownDown'),
  flatDownDown(-1, -2, '↓↓♭', 'FlatDownDown'),
  flatDown(-1, -1, '↓♭', 'FlatDown'),
  flatUp(-1, 1, '↑♭', 'FlatUp'),
  flatUpUp(-1, 2, '↑↑♭', 'FlatUpUp'),
  flatUpUpUp(-1, 3, '↑↑↑♭', 'FlatUpUpUp'),
  naturalDownDownDown(0, -3, '↓↓↓', 'NaturalDownDownDown'),
  naturalDownDown(0, -2, '↓↓', 'NaturalDownDown'),
  naturalDown(0, -1, '↓', 'NaturalDown'),
  naturalUp(0, 1, '↑', 'NaturalUp'),
  naturalUpUp(0, 2, '↑↑', 'NaturalUpUp'),
  naturalUpUpUp(0, 3, '↑↑↑', 'NaturalUpUpUp'),
  sharpDownDownDown(1, -3, '↓↓↓♯', 'SharpDownDownDown'),
  sharpDownDown(1, -2, '↓↓♯', 'SharpDownDown'),
  sharpDown(1, -1, '↓♯', 'SharpDown'),
  sharpUp(1, 1, '↑♯', 'SharpUp'),
  sharpUpUp(1, 2, '↑↑♯', 'SharpUpUp'),
  sharpUpUpUp(1, 3, '↑↑↑♯', 'SharpUpUpUp'),
  sharpSharpDownDownDown(2, -3, '↓↓↓𝄪', 'SharpSharpDownDownDown'),
  sharpSharpDownDown(2, -2, '↓↓𝄪', 'SharpSharpDownDown'),
  sharpSharpDown(2, -1, '↓𝄪', 'SharpSharpDown'),
  sharpSharpUp(2, 1, '↑𝄪', 'SharpSharpUp'),
  sharpSharpUpUp(2, 2, '↑↑𝄪', 'SharpSharpUpUp'),
  sharpSharpUpUpUp(2, 3, '↑↑↑𝄪', 'SharpSharpUpUpUp'),
  sharpSharpSharpDownDownDown(3, -3, '↓↓↓♯♯♯', 'SharpSharpSharpDownDownDown'),
  sharpSharpSharpDownDown(3, -2, '↓↓♯♯♯', 'SharpSharpSharpDownDown'),
  sharpSharpSharpDown(3, -1, '↓♯♯♯', 'SharpSharpSharpDown'),
  sharpSharpSharpUp(3, 1, '↑♯♯♯', 'SharpSharpSharpUp'),
  sharpSharpSharpUpUp(3, 2, '↑↑♯♯♯', 'SharpSharpSharpUpUp'),
  sharpSharpSharpUpUpUp(3, 3, '↑↑↑♯♯♯', 'SharpSharpSharpUpUpUp');

  const NoteModifier(
    this.semitoneOffset,
    this.arrowOffset,
    this.symbol,
    this.kotlinName,
  );

  final int semitoneOffset;
  final int arrowOffset;
  final String symbol;
  final String kotlinName;

  /// Looks up a [NoteModifier] by chromatic [sharpness] (-3..+3) and
  /// microtonal [ups] (-3..+3), returning null if outside the 49-entry table.
  static NoteModifier? fromSharpnessAndUps(int sharpness, int ups) {
    for (final mod in values) {
      if (mod.semitoneOffset == sharpness && mod.arrowOffset == ups) {
        return mod;
      }
    }
    return null;
  }

  /// Parses a Kotlin enum name, Dart enum name, or accidental symbol token.
  static NoteModifier? fromKotlinName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return NoteModifier.none;
    final lower = trimmed.toLowerCase();
    for (final mod in values) {
      if (mod.kotlinName.toLowerCase() == lower ||
          mod.name.toLowerCase() == lower) {
        return mod;
      }
    }
    switch (lower) {
      case '#':
      case '♯':
        return NoteModifier.sharp;
      case 'b':
      case '♭':
        return NoteModifier.flat;
      case '##':
      case '𝄪':
      case 'doublesharp':
        return NoteModifier.doubleSharp;
      case 'bb':
      case '𝄫':
      case 'doubleflat':
        return NoteModifier.doubleFlat;
      case '###':
      case '♯♯♯':
      case 'triplesharp':
        return NoteModifier.sharpSharpSharp;
      case 'bbb':
      case '♭♭♭':
      case 'tripleflat':
        return NoteModifier.flatFlatFlat;
      default:
        return null;
    }
  }
}

/// A representation of a musical note including its accidental, octave, and enharmonics.
class MusicalNote extends Equatable {
  const MusicalNote({
    required this.base,
    this.modifier = NoteModifier.none,
    required this.octave,
    this.octaveOffset = 0,
    this.enharmonicBase,
    this.enharmonicModifier,
    this.enharmonicOctaveOffset = 0,
    this.customName,
  });

  final BaseNote base;
  final NoteModifier modifier;
  final int octave;
  final int octaveOffset;
  final BaseNote? enharmonicBase;
  final NoteModifier? enharmonicModifier;
  final int enharmonicOctaveOffset;
  final String? customName;

  /// Effective printed/sounding octave for the primary spelling.
  int get effectiveOctave => octave + octaveOffset;

  /// Effective printed/sounding octave for the enharmonic spelling.
  int get effectiveEnharmonicOctave => octave + enharmonicOctaveOffset;

  /// Semitone offsets of diatonic base notes relative to C.
  static const Map<BaseNote, int> _baseSemitones = {
    BaseNote.c: 0,
    BaseNote.d: 2,
    BaseNote.e: 4,
    BaseNote.f: 5,
    BaseNote.g: 7,
    BaseNote.a: 9,
    BaseNote.b: 11,
  };

  /// Constructs a [MusicalNote] from a MIDI note number (where 60 is C4 and 69 is A4).
  factory MusicalNote.fromMidiNumber(
    int midiNumber, {
    bool preferSharp = true,
  }) {
    final octave = (midiNumber / 12.0).floor() - 1;
    final pitchClass = midiNumber % 12;

    switch (pitchClass) {
      case 0:
        return MusicalNote(base: BaseNote.c, octave: octave);
      case 1:
        return preferSharp
            ? MusicalNote(
                base: BaseNote.c,
                modifier: NoteModifier.sharp,
                octave: octave,
                enharmonicBase: BaseNote.d,
                enharmonicModifier: NoteModifier.flat,
              )
            : MusicalNote(
                base: BaseNote.d,
                modifier: NoteModifier.flat,
                octave: octave,
                enharmonicBase: BaseNote.c,
                enharmonicModifier: NoteModifier.sharp,
              );
      case 2:
        return MusicalNote(base: BaseNote.d, octave: octave);
      case 3:
        return preferSharp
            ? MusicalNote(
                base: BaseNote.d,
                modifier: NoteModifier.sharp,
                octave: octave,
                enharmonicBase: BaseNote.e,
                enharmonicModifier: NoteModifier.flat,
              )
            : MusicalNote(
                base: BaseNote.e,
                modifier: NoteModifier.flat,
                octave: octave,
                enharmonicBase: BaseNote.d,
                enharmonicModifier: NoteModifier.sharp,
              );
      case 4:
        return MusicalNote(base: BaseNote.e, octave: octave);
      case 5:
        return MusicalNote(base: BaseNote.f, octave: octave);
      case 6:
        return preferSharp
            ? MusicalNote(
                base: BaseNote.f,
                modifier: NoteModifier.sharp,
                octave: octave,
                enharmonicBase: BaseNote.g,
                enharmonicModifier: NoteModifier.flat,
              )
            : MusicalNote(
                base: BaseNote.g,
                modifier: NoteModifier.flat,
                octave: octave,
                enharmonicBase: BaseNote.f,
                enharmonicModifier: NoteModifier.sharp,
              );
      case 7:
        return MusicalNote(base: BaseNote.g, octave: octave);
      case 8:
        return preferSharp
            ? MusicalNote(
                base: BaseNote.g,
                modifier: NoteModifier.sharp,
                octave: octave,
                enharmonicBase: BaseNote.a,
                enharmonicModifier: NoteModifier.flat,
              )
            : MusicalNote(
                base: BaseNote.a,
                modifier: NoteModifier.flat,
                octave: octave,
                enharmonicBase: BaseNote.g,
                enharmonicModifier: NoteModifier.sharp,
              );
      case 9:
        return MusicalNote(base: BaseNote.a, octave: octave);
      case 10:
        return preferSharp
            ? MusicalNote(
                base: BaseNote.a,
                modifier: NoteModifier.sharp,
                octave: octave,
                enharmonicBase: BaseNote.b,
                enharmonicModifier: NoteModifier.flat,
              )
            : MusicalNote(
                base: BaseNote.b,
                modifier: NoteModifier.flat,
                octave: octave,
                enharmonicBase: BaseNote.a,
                enharmonicModifier: NoteModifier.sharp,
              );
      case 11:
        return MusicalNote(base: BaseNote.b, octave: octave);
      default:
        return MusicalNote(base: BaseNote.c, octave: octave);
    }
  }

  /// The standard MIDI note number corresponding to this note (C4 = 60, A4 = 69).
  int get midiNumber {
    final baseOffset = _baseSemitones[base]!;
    return (effectiveOctave + 1) * 12 + baseOffset + modifier.semitoneOffset;
  }

  /// Returns standard scientific pitch representation, e.g., "A4" or "C♯3".
  String get name =>
      customName ??
      '${base.name.toUpperCase()}${modifier.symbol}$effectiveOctave';

  /// Returns pitch class name without octave, e.g., "A" or "C♯".
  String get pitchClassName {
    if (customName != null) {
      return customName!.replaceAll(RegExp(r'-?\d+'), '');
    }
    return '${base.name.toUpperCase()}${modifier.symbol}';
  }

  /// Returns a copy with specified fields replaced.
  MusicalNote copyWith({
    BaseNote? base,
    NoteModifier? modifier,
    int? octave,
    int? octaveOffset,
    BaseNote? enharmonicBase,
    bool clearEnharmonic = false,
    NoteModifier? enharmonicModifier,
    int? enharmonicOctaveOffset,
    String? customName,
    bool clearCustomName = false,
  }) {
    return MusicalNote(
      base: base ?? this.base,
      modifier: modifier ?? this.modifier,
      octave: octave ?? this.octave,
      octaveOffset: octaveOffset ?? this.octaveOffset,
      enharmonicBase: clearEnharmonic
          ? null
          : (enharmonicBase ?? this.enharmonicBase),
      enharmonicModifier: clearEnharmonic
          ? null
          : (enharmonicModifier ?? this.enharmonicModifier),
      enharmonicOctaveOffset: clearEnharmonic
          ? 0
          : (enharmonicOctaveOffset ?? this.enharmonicOctaveOffset),
      customName: clearCustomName ? null : (customName ?? this.customName),
    );
  }

  /// Swaps primary and enharmonic spellings if an enharmonic spelling exists.
  MusicalNote switchEnharmonic() {
    if (enharmonicBase == null) return this;
    return MusicalNote(
      base: enharmonicBase!,
      modifier: enharmonicModifier ?? NoteModifier.none,
      octave: octave,
      octaveOffset: enharmonicOctaveOffset,
      enharmonicBase: base,
      enharmonicModifier: modifier,
      enharmonicOctaveOffset: octaveOffset,
      customName: customName,
    );
  }

  /// Returns whether this note represents the same pitch class and octave as [other],
  /// taking enharmonic spelling into consideration if [matchEnharmonic] is true.
  bool matches(
    MusicalNote other, {
    bool matchEnharmonic = true,
    bool ignoreOctave = false,
  }) {
    if (customName != null && other.customName != null) {
      return customName == other.customName;
    }
    if (base == other.base &&
        modifier == other.modifier &&
        (ignoreOctave || effectiveOctave == other.effectiveOctave)) {
      return true;
    }
    if (matchEnharmonic) {
      if (enharmonicBase != null &&
          enharmonicBase == other.base &&
          (enharmonicModifier ?? NoteModifier.none) == other.modifier &&
          (ignoreOctave ||
              effectiveEnharmonicOctave == other.effectiveOctave)) {
        return true;
      }
      if (other.enharmonicBase != null &&
          base == other.enharmonicBase &&
          modifier == (other.enharmonicModifier ?? NoteModifier.none) &&
          (ignoreOctave ||
              effectiveOctave == other.effectiveEnharmonicOctave)) {
        return true;
      }
      if (enharmonicBase != null &&
          other.enharmonicBase != null &&
          enharmonicBase == other.enharmonicBase &&
          (enharmonicModifier ?? NoteModifier.none) ==
              (other.enharmonicModifier ?? NoteModifier.none) &&
          (ignoreOctave ||
              effectiveEnharmonicOctave == other.effectiveEnharmonicOctave)) {
        return true;
      }
    }
    return false;
  }

  @override
  List<Object?> get props => [
    base,
    modifier,
    octave,
    octaveOffset,
    enharmonicBase,
    enharmonicModifier,
    enharmonicOctaveOffset,
    customName,
  ];
}
