import '../models/musical_note.dart';

/// Helper utilities for parsing and formatting note strings within Scala (.scl) files.
class ScalaNoteHelper {
  ScalaNoteHelper._();

  static const String notePrefix = 'note=';

  /// Parses a note assignment string, which can be in forms like:
  /// - "note=D"
  /// - "note=C#"
  /// - "note=Eb"
  /// - "note=F#+1"
  /// - "note=C#/Db"
  /// - "note=-/C"
  static MusicalNote? parseNoteAssignment(String string) {
    final trimmed = string.trim();
    if (!trimmed.startsWith(notePrefix)) return null;

    final noteBody = trimmed.substring(notePrefix.length).trim();
    return parseNoteString(noteBody);
  }

  /// Parses an isolated note specification (e.g. "C#", "Eb", "C#/Db", "A4").
  static MusicalNote? parseNoteString(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return null;

    String primaryPart = trimmed;
    String? enharmonicPart;

    if (trimmed.contains('/')) {
      final parts = trimmed.split('/');
      primaryPart = parts[0].trim();
      if (parts.length > 1) {
        enharmonicPart = parts[1].trim();
      }
    }

    final primary = primaryPart != '-' && primaryPart.isNotEmpty
        ? _parseSingleNote(primaryPart)
        : null;

    final enharmonic =
        enharmonicPart != null &&
            enharmonicPart != '-' &&
            enharmonicPart.isNotEmpty
        ? _parseSingleNote(enharmonicPart)
        : null;

    if (primary == null && enharmonic == null) return null;

    if (primary != null) {
      return MusicalNote(
        base: primary.base,
        modifier: primary.modifier,
        octave: primary.octave,
        octaveOffset: primary.octaveOffset,
        enharmonicBase: enharmonic?.base,
        enharmonicModifier: enharmonic?.modifier,
        enharmonicOctaveOffset: enharmonic?.octaveOffset ?? 0,
      );
    } else {
      // Only enharmonic was specified (e.g. "-/C")
      return MusicalNote(
        base: enharmonic!.base,
        modifier: enharmonic.modifier,
        octave: enharmonic.octave,
        octaveOffset: enharmonic.octaveOffset,
      );
    }
  }

  static MusicalNote? _parseSingleNote(String string) {
    if (string.isEmpty) return null;

    // Optional leading microtonal arrows (e.g. ↑, ↓, ^, v)
    var working = string.trim();
    var arrowOffset = 0;
    while (working.isNotEmpty) {
      final ch = working[0];
      if (ch == '↑' || ch == '^') {
        arrowOffset++;
        working = working.substring(1);
      } else if (ch == '↓' || ch == 'v') {
        arrowOffset--;
        working = working.substring(1);
      } else {
        break;
      }
    }
    working = working.trim();
    if (working.isEmpty) return null;

    // Match base note
    final firstChar = working[0].toUpperCase();
    final base = _charToBaseNote(firstChar);
    if (base == null) return null;

    var rest = working.substring(1).trim();

    // Support arrows appearing between base note and accidental as well
    while (rest.isNotEmpty) {
      final ch = rest[0];
      if (ch == '↑' || ch == '^') {
        arrowOffset++;
        rest = rest.substring(1);
      } else if (ch == '↓' || ch == 'v') {
        arrowOffset--;
        rest = rest.substring(1);
      } else {
        break;
      }
    }
    rest = rest.trim();

    // Match accidental sharpness modifier (always slice by exact token.length for surrogate pairs)
    var sharpness = 0;
    const sharpTokens = <(String token, int sharpness)>[
      ('###', 3),
      ('♯♯♯', 3),
      ('bbb', -3),
      ('♭♭♭', -3),
      ('##', 2),
      ('𝄪', 2),
      ('bb', -2),
      ('𝄫', -2),
      ('#', 1),
      ('♯', 1),
      ('b', -1),
      ('♭', -1),
    ];
    for (final entry in sharpTokens) {
      if (rest.startsWith(entry.$1)) {
        sharpness = entry.$2;
        rest = rest.substring(entry.$1.length).trim();
        break;
      }
    }

    final modifier =
        NoteModifier.fromSharpnessAndUps(
          sharpness.clamp(-3, 3),
          arrowOffset.clamp(-3, 3),
        ) ??
        NoteModifier.none;

    // Match signed relative octave offset (e.g., "+1", "-1") or unsigned absolute octave (e.g., "4")
    int octave = 4;
    int octaveOffset = 0;
    final signedMatch = RegExp(r'^([+-]\d+)').firstMatch(rest);
    if (signedMatch != null) {
      octaveOffset = int.tryParse(signedMatch.group(1)!) ?? 0;
    } else {
      final unsignedMatch = RegExp(r'^(\d+)').firstMatch(rest);
      if (unsignedMatch != null) {
        octave = int.tryParse(unsignedMatch.group(1)!) ?? 4;
      }
    }

    return MusicalNote(
      base: base,
      modifier: modifier,
      octave: octave,
      octaveOffset: octaveOffset,
    );
  }

  static BaseNote? _charToBaseNote(String char) {
    switch (char) {
      case 'C':
        return BaseNote.c;
      case 'D':
        return BaseNote.d;
      case 'E':
        return BaseNote.e;
      case 'F':
        return BaseNote.f;
      case 'G':
        return BaseNote.g;
      case 'A':
        return BaseNote.a;
      case 'B':
        return BaseNote.b;
      default:
        return null;
    }
  }

  /// Formats a [MusicalNote] for inclusion in a Scala file line (e.g. "C#", "C#/Db").
  static String formatNoteForScala(
    MusicalNote note, {
    bool includeOctave = false,
  }) {
    String formatOffsetOrOctave(int octave, int offset) {
      if (offset != 0) {
        return offset > 0 ? '+$offset' : '$offset';
      }
      return includeOctave ? '$octave' : '';
    }

    final buffer = StringBuffer();
    buffer.write(note.base.name.toUpperCase());
    buffer.write(_modifierToString(note.modifier));
    buffer.write(formatOffsetOrOctave(note.octave, note.octaveOffset));

    if (note.enharmonicBase != null) {
      buffer.write('/');
      buffer.write(note.enharmonicBase!.name.toUpperCase());
      buffer.write(
        _modifierToString(note.enharmonicModifier ?? NoteModifier.none),
      );
      buffer.write(
        formatOffsetOrOctave(note.octave, note.enharmonicOctaveOffset),
      );
    }

    return buffer.toString();
  }

  static String _modifierToString(NoteModifier modifier) {
    final arrows = modifier.arrowOffset > 0
        ? ('↑' * modifier.arrowOffset)
        : (modifier.arrowOffset < 0 ? ('↓' * (-modifier.arrowOffset)) : '');
    final sharpPart = switch (modifier.semitoneOffset) {
      -3 => 'bbb',
      -2 => 'bb',
      -1 => 'b',
      1 => '#',
      2 => '##',
      3 => '###',
      _ => '',
    };
    return '$arrows$sharpPart';
  }
}
