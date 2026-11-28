import '../models/musical_note.dart';
import 'chain_of_fifths.dart';
import 'note_names_edo_generator.dart';

/// Port of Kotlin `NoteNamesChainOfFifthsGenerator` producing collision-free
/// spellings along a chain of fifths (such as 15-note Extended Meantone).
class NoteNamesChainOfFifthsGenerator {
  NoteNamesChainOfFifthsGenerator._();

  static const List<MusicalNote> _possibleRoots = [
    MusicalNote(base: BaseNote.c, octave: 4),
    MusicalNote(base: BaseNote.c, modifier: NoteModifier.sharp, octave: 4),
    MusicalNote(base: BaseNote.d, modifier: NoteModifier.flat, octave: 4),
    MusicalNote(base: BaseNote.d, octave: 4),
    MusicalNote(base: BaseNote.d, modifier: NoteModifier.sharp, octave: 4),
    MusicalNote(base: BaseNote.e, modifier: NoteModifier.flat, octave: 4),
    MusicalNote(base: BaseNote.e, octave: 4),
    MusicalNote(base: BaseNote.f, octave: 4),
    MusicalNote(base: BaseNote.f, modifier: NoteModifier.sharp, octave: 4),
    MusicalNote(base: BaseNote.g, modifier: NoteModifier.flat, octave: 4),
    MusicalNote(base: BaseNote.g, octave: 4),
    MusicalNote(base: BaseNote.g, modifier: NoteModifier.sharp, octave: 4),
    MusicalNote(base: BaseNote.a, modifier: NoteModifier.flat, octave: 4),
    MusicalNote(base: BaseNote.a, octave: 4),
    MusicalNote(base: BaseNote.a, modifier: NoteModifier.sharp, octave: 4),
    MusicalNote(base: BaseNote.b, modifier: NoteModifier.flat, octave: 4),
    MusicalNote(base: BaseNote.b, octave: 4),
  ];

  /// Standard root notes allowed for chain-of-fifths temperaments.
  static List<MusicalNote> possibleRootNotes() => _possibleRoots;

  /// Generates ordered note names matching the sorted pitches of [chain].
  static GeneratedNoteNames? getNoteNames(
    ChainOfFifths chain, {
    MusicalNote? rootNote,
  }) {
    final effectiveRoot =
        rootNote ?? const MusicalNote(base: BaseNote.c, octave: 4);
    final size = chain.size;
    if (chain.rootIndex < 0 || chain.rootIndex >= size) {
      return null;
    }

    final names = List<MusicalNote>.filled(
      size,
      const MusicalNote(base: BaseNote.c, octave: 4),
    );
    names[chain.rootIndex] = MusicalNote(
      base: effectiveRoot.base,
      modifier: effectiveRoot.modifier,
      octave: 4,
      enharmonicBase: effectiveRoot.enharmonicBase,
      enharmonicModifier: effectiveRoot.enharmonicModifier,
    );

    // Traverse upward fifths
    var cursor = _NoteWithSharpness.fromModifier(
      effectiveRoot.base,
      effectiveRoot.modifier,
    );
    var enhCursor = effectiveRoot.enharmonicBase != null
        ? _NoteWithSharpness.fromModifier(
            effectiveRoot.enharmonicBase!,
            effectiveRoot.enharmonicModifier ?? NoteModifier.none,
          )
        : null;
    if (cursor == null) return null;

    for (var i = chain.rootIndex; i < chain.fifths.length; i++) {
      cursor = cursor!.nextFifth();
      final mod = cursor.modifier;
      if (mod == null) return null;
      enhCursor = enhCursor?.nextFifth();
      final enhMod = enhCursor?.modifier;
      names[i + 1] = MusicalNote(
        base: cursor.note,
        modifier: mod,
        octave: 4,
        enharmonicBase: enhMod != null ? enhCursor!.note : null,
        enharmonicModifier: enhMod,
      );
    }

    // Traverse downward fifths
    cursor = _NoteWithSharpness.fromModifier(
      effectiveRoot.base,
      effectiveRoot.modifier,
    );
    enhCursor = effectiveRoot.enharmonicBase != null
        ? _NoteWithSharpness.fromModifier(
            effectiveRoot.enharmonicBase!,
            effectiveRoot.enharmonicModifier ?? NoteModifier.none,
          )
        : null;

    for (var i = chain.rootIndex - 1; i >= 0; i--) {
      cursor = cursor!.previousFifth();
      final mod = cursor.modifier;
      if (mod == null) return null;
      enhCursor = enhCursor?.previousFifth();
      final enhMod = enhCursor?.modifier;
      names[i] = MusicalNote(
        base: cursor.note,
        modifier: mod,
        octave: 4,
        enharmonicBase: enhMod != null ? enhCursor!.note : null,
        enharmonicModifier: enhMod,
      );
    }

    // Pair with ratios and sort in ascending pitch order
    final ratios = chain.getRatiosAlongFifths();
    final zipped = List.generate(
      size,
      (i) => (ratio: ratios[i], note: names[i]),
    );
    zipped.sort((a, b) => a.ratio.compareTo(b.ratio));
    final sortedNames = zipped.map((e) => e.note).toList();

    // Locate octave-switch boundary (nearest note to C with smallest sharpness measure)
    var octaveSwitchIndex = 0;
    var bestMeasure = 1 << 30;
    for (var i = 0; i < sortedNames.length; i++) {
      final n = sortedNames[i];
      final rawMeasure =
          10000 * _baseToIndex(n.base) + n.modifier.semitoneOffset;
      final measure = rawMeasure >= 0 ? rawMeasure : rawMeasure + 10000 * 12;
      if (measure < bestMeasure) {
        bestMeasure = measure;
        octaveSwitchIndex = i;
      }
    }

    for (var index = 0; index < sortedNames.length; index++) {
      final noteInArray = sortedNames[index];
      var indexRelativeToOctave = index - octaveSwitchIndex;
      if (indexRelativeToOctave > sortedNames.length ~/ 2) {
        indexRelativeToOctave -= sortedNames.length;
      } else if (indexRelativeToOctave <= -(sortedNames.length ~/ 2)) {
        indexRelativeToOctave += sortedNames.length;
      }

      final noteIndex = _baseToIndex(noteInArray.base);
      if (indexRelativeToOctave < 0 && noteIndex <= _baseToIndex(BaseNote.d)) {
        sortedNames[index] = noteInArray.copyWith(octaveOffset: 1);
      } else if (indexRelativeToOctave > 0 &&
          noteIndex >= _baseToIndex(BaseNote.a)) {
        sortedNames[index] = noteInArray.copyWith(octaveOffset: -1);
      }
    }

    final baseOctave = rootNote?.effectiveOctave ?? 4;
    final octaveAssigned = List<MusicalNote>.generate(sortedNames.length, (i) {
      final oct = (octaveSwitchIndex > 0 && i >= octaveSwitchIndex)
          ? baseOctave + 1
          : baseOctave;
      return sortedNames[i].copyWith(octave: oct);
    });

    return GeneratedNoteNames(
      notes: List<MusicalNote>.unmodifiable(octaveAssigned),
      octaveSwitchIndex: octaveSwitchIndex,
    );
  }

  static int _baseToIndex(BaseNote base) {
    return switch (base) {
      BaseNote.c => 0,
      BaseNote.d => 1,
      BaseNote.e => 2,
      BaseNote.f => 3,
      BaseNote.g => 4,
      BaseNote.a => 5,
      BaseNote.b => 6,
    };
  }
}

class _NoteWithSharpness {
  const _NoteWithSharpness(this.note, this.sharpness);

  final BaseNote note;
  final int sharpness;

  static _NoteWithSharpness? fromModifier(
    BaseNote base,
    NoteModifier modifier,
  ) {
    if (modifier.arrowOffset != 0) return null;
    if (modifier.semitoneOffset < -3 || modifier.semitoneOffset > 3) {
      return null;
    }
    return _NoteWithSharpness(base, modifier.semitoneOffset);
  }

  NoteModifier? get modifier => NoteModifier.fromSharpnessAndUps(sharpness, 0);

  _NoteWithSharpness nextFifth() {
    return switch (note) {
      BaseNote.c => _NoteWithSharpness(BaseNote.g, sharpness),
      BaseNote.d => _NoteWithSharpness(BaseNote.a, sharpness),
      BaseNote.e => _NoteWithSharpness(BaseNote.b, sharpness),
      BaseNote.f => _NoteWithSharpness(BaseNote.c, sharpness),
      BaseNote.g => _NoteWithSharpness(BaseNote.d, sharpness),
      BaseNote.a => _NoteWithSharpness(BaseNote.e, sharpness),
      BaseNote.b => _NoteWithSharpness(BaseNote.f, sharpness + 1),
    };
  }

  _NoteWithSharpness previousFifth() {
    return switch (note) {
      BaseNote.c => _NoteWithSharpness(BaseNote.f, sharpness),
      BaseNote.d => _NoteWithSharpness(BaseNote.g, sharpness),
      BaseNote.e => _NoteWithSharpness(BaseNote.a, sharpness),
      BaseNote.f => _NoteWithSharpness(BaseNote.b, sharpness - 1),
      BaseNote.g => _NoteWithSharpness(BaseNote.c, sharpness),
      BaseNote.a => _NoteWithSharpness(BaseNote.d, sharpness),
      BaseNote.b => _NoteWithSharpness(BaseNote.e, sharpness),
    };
  }
}
