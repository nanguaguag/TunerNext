import 'dart:math' as math;
import '../models/musical_note.dart';

/// Generated note sequence with its octave-switch index.
class GeneratedNoteNames {
  const GeneratedNoteNames({
    required this.notes,
    required this.octaveSwitchIndex,
  });

  final List<MusicalNote> notes;
  final int octaveSwitchIndex;
}

/// Port of Kotlin `NoteNamesEDOGenerator` generating historically consistent
/// note spellings and enharmonic pairs for 1..72 EDO divisions.
class NoteNamesEDOGenerator {
  NoteNamesEDOGenerator._();

  static const _baseNoteSteps = <(BaseNote from, BaseNote to, _Second second)>[
    (BaseNote.c, BaseNote.d, _Second.maj),
    (BaseNote.d, BaseNote.e, _Second.maj),
    (BaseNote.e, BaseNote.f, _Second.min),
    (BaseNote.f, BaseNote.g, _Second.maj),
    (BaseNote.g, BaseNote.a, _Second.maj),
    (BaseNote.a, BaseNote.b, _Second.maj),
    (BaseNote.b, BaseNote.c, _Second.min),
  ];

  /// Returns the allowed root notes for an EDO temperament with [notesPerOctave].
  static List<MusicalNote> possibleRootNotes(int notesPerOctave) {
    if (notesPerOctave <= 0 || notesPerOctave > 72) {
      return const [];
    }
    return _generateNoteNamesImpl(notesPerOctave);
  }

  /// Generates the [notesPerOctave] note spellings rotated to begin on [rootNote].
  static GeneratedNoteNames? getNoteNames(
    int notesPerOctave, {
    MusicalNote? rootNote,
  }) {
    if (notesPerOctave <= 0 || notesPerOctave > 72) {
      return null;
    }

    var notes = _generateNoteNamesImpl(notesPerOctave, rootNote: rootNote);
    final incrementOctaveAt = notes.first;

    if (rootNote != null) {
      var shiftLeft = notes.indexWhere(
        (n) => n.base == rootNote.base && n.modifier == rootNote.modifier,
      );
      if (shiftLeft < 0) {
        shiftLeft = notes.indexWhere(
          (n) => n.matches(rootNote, matchEnharmonic: true, ignoreOctave: true),
        );
      }
      if (shiftLeft > 0) {
        notes = [...notes.sublist(shiftLeft), ...notes.sublist(0, shiftLeft)];
      }
    }

    var octaveSwitchIndex = notes.indexOf(incrementOctaveAt);
    if (octaveSwitchIndex < 0) octaveSwitchIndex = 0;

    final baseOctave = rootNote?.effectiveOctave ?? 4;
    final octaveAssigned = List<MusicalNote>.generate(notes.length, (i) {
      final oct = (octaveSwitchIndex > 0 && i >= octaveSwitchIndex)
          ? baseOctave + 1
          : baseOctave;
      return notes[i].copyWith(octave: oct);
    });

    return GeneratedNoteNames(
      notes: List<MusicalNote>.unmodifiable(octaveAssigned),
      octaveSwitchIndex: octaveSwitchIndex,
    );
  }

  static List<MusicalNote> _generateNoteNamesImpl(
    int notesPerOctave, {
    MusicalNote? rootNote,
  }) {
    switch (notesPerOctave) {
      case 1:
        return const [MusicalNote(base: BaseNote.c, octave: 4)];
      case 2:
        return const [
          MusicalNote(base: BaseNote.c, octave: 4),
          MusicalNote(
            base: BaseNote.f,
            modifier: NoteModifier.sharp,
            octave: 4,
            enharmonicBase: BaseNote.g,
            enharmonicModifier: NoteModifier.flat,
          ),
        ];
      case 3:
        final names12 = _generateNoteNamesImpl(12);
        return List<MusicalNote>.generate(3, (i) => names12[4 * i]);
      case 4:
        final names12 = _generateNoteNamesImpl(12);
        return List<MusicalNote>.generate(4, (i) => names12[3 * i]);
      case 6:
        final names12 = _generateNoteNamesImpl(12);
        final evenScale = List<MusicalNote>.generate(6, (i) => names12[2 * i]);
        final oddScale = List<MusicalNote>.generate(
          6,
          (i) => names12[2 * i + 1],
        );
        if (rootNote != null &&
            !evenScale.any(
              (n) => n.matches(
                rootNote,
                matchEnharmonic: true,
                ignoreOctave: true,
              ),
            ) &&
            oddScale.any(
              (n) => n.matches(
                rootNote,
                matchEnharmonic: true,
                ignoreOctave: true,
              ),
            )) {
          return oddScale;
        }
        return evenScale;
      case 8:
        final names24 = _generateNoteNamesImpl(24);
        return List<MusicalNote>.generate(8, (i) => names24[3 * i]);
    }

    final fifthTmp = (notesPerOctave * (math.log(1.5) / math.ln2)).round();
    final fifth = (5 * fifthTmp > 3 * notesPerOctave) ? fifthTmp - 1 : fifthTmp;

    final maj2 = 2 * fifth - notesPerOctave;
    final min2 = 3 * notesPerOctave - 5 * fifth;
    final aug1 = 7 * fifth - 4 * notesPerOctave;

    final min2Items = _generateNoteModifiers(min2, aug1);
    final maj2Items = _generateNoteModifiers(maj2, aug1);

    var lastBaseNoteStep = _baseNoteSteps.last;
    final names = List<MusicalNote>.filled(
      notesPerOctave,
      const MusicalNote(base: BaseNote.a, octave: 4),
    );

    var count = 0;
    for (final baseNoteStep in _baseNoteSteps) {
      final secondIntervalItems = baseNoteStep.$3 == _Second.min
          ? min2Items
          : maj2Items;
      final lastSecondIntervalItems = lastBaseNoteStep.$3 == _Second.min
          ? min2Items
          : maj2Items;

      for (var index = 0; index < secondIntervalItems.length; index++) {
        final item = secondIntervalItems[index];
        if (index == 0 && lastSecondIntervalItems.isEmpty) {
          names[count] = MusicalNote(
            base: lastBaseNoteStep.$1,
            modifier: NoteModifier.none,
            octave: 4,
            octaveOffset: lastBaseNoteStep.$2 == _baseNoteSteps.first.$1
                ? -1
                : 0,
            enharmonicBase: lastBaseNoteStep.$2,
            enharmonicModifier: NoteModifier.none,
            enharmonicOctaveOffset: 0,
          );
        } else {
          final baseNote = switch (item.note0Index) {
            0 => baseNoteStep.$1,
            1 => baseNoteStep.$2,
            _ => throw StateError(
              'Invalid base note step, note0Index=${item.note0Index}',
            ),
          };
          final BaseNote? enharmonicBaseNote = switch (item.note1Index) {
            0 => baseNoteStep.$1,
            1 => baseNoteStep.$2,
            _ => null,
          };

          var octaveOffset = 0;
          var enharmonicOctaveOffset = 0;
          if (baseNoteStep.$2 == _baseNoteSteps.first.$1) {
            if (baseNote == baseNoteStep.$2) {
              octaveOffset = 1;
            } else if (enharmonicBaseNote == baseNoteStep.$2) {
              enharmonicOctaveOffset = 1;
            }
          }

          names[count] = MusicalNote(
            base: baseNote,
            modifier: item.modifier0,
            octave: 4,
            octaveOffset: octaveOffset,
            enharmonicBase: enharmonicBaseNote,
            enharmonicModifier: enharmonicBaseNote == null
                ? null
                : item.modifier1,
            enharmonicOctaveOffset: enharmonicOctaveOffset,
          );
        }
        count += 1;
      }
      lastBaseNoteStep = baseNoteStep;
    }

    return names;
  }

  static List<_GeneralSecondIntervalItem> _generateNoteModifiers(
    int numSteps,
    int aug1,
  ) {
    if (numSteps <= 0) return const [];

    const maxHigherComplexityOfEnharmonic = 0;
    var sharpness = 0;
    var ups = 0;
    final absAug1 = aug1.abs();
    final signAug1 = aug1.sign;
    final maxUps = (aug1 ~/ 2).abs();

    final modifiers = List<_ExtendedModifier>.generate(numSteps - 1, (_) {
      ups += 1;
      if (ups > maxUps) {
        ups -= absAug1;
        sharpness += signAug1;
      }
      return _ExtendedModifier(sharpness, ups);
    });

    return List<_GeneralSecondIntervalItem>.generate(numSteps, (i) {
      if (i == 0) {
        return const _GeneralSecondIntervalItem(
          note0Index: 0,
          modifier0: NoteModifier.none,
          note1Index: _GeneralSecondIntervalItem.notDefined,
          modifier1: NoteModifier.none,
        );
      }

      final iMod = i - 1;
      final mod1 = modifiers[iMod];
      final mod2Raw = modifiers[modifiers.length - iMod - 1];
      final mod2 = _ExtendedModifier(-mod2Raw.sharpness, -mod2Raw.ups);

      final numMods1 = mod1.sharpness.abs() + mod1.ups.abs();
      final numMods2 = mod2.sharpness.abs() + mod2.ups.abs();

      if (numMods1 > numMods2 + maxHigherComplexityOfEnharmonic) {
        return _GeneralSecondIntervalItem(
          note0Index: 1,
          modifier0: _toNoteModifier(mod2),
          note1Index: _GeneralSecondIntervalItem.notDefined,
          modifier1: NoteModifier.none,
        );
      } else if (numMods2 > numMods1 + maxHigherComplexityOfEnharmonic) {
        return _GeneralSecondIntervalItem(
          note0Index: 0,
          modifier0: _toNoteModifier(mod1),
          note1Index: _GeneralSecondIntervalItem.notDefined,
          modifier1: NoteModifier.none,
        );
      } else {
        return _GeneralSecondIntervalItem(
          note0Index: 0,
          modifier0: _toNoteModifier(mod1),
          note1Index: 1,
          modifier1: _toNoteModifier(mod2),
        );
      }
    });
  }

  static NoteModifier _toNoteModifier(_ExtendedModifier mod) {
    final resolved = NoteModifier.fromSharpnessAndUps(mod.sharpness, mod.ups);
    if (resolved == null) {
      throw ArgumentError(
        'Unknown NoteModifier for sharpness=${mod.sharpness}, ups=${mod.ups}',
      );
    }
    return resolved;
  }
}

enum _Second { maj, min }

class _ExtendedModifier {
  const _ExtendedModifier(this.sharpness, this.ups);
  final int sharpness;
  final int ups;
}

class _GeneralSecondIntervalItem {
  const _GeneralSecondIntervalItem({
    required this.note0Index,
    required this.modifier0,
    required this.note1Index,
    required this.modifier1,
  });

  static const int notDefined = -0x80000000;

  final int note0Index;
  final NoteModifier modifier0;
  final int note1Index;
  final NoteModifier modifier1;
}
