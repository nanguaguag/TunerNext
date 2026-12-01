import '../models/musical_note.dart';
import '../scala/scala_scale.dart';
import '../tuning/tuning_math.dart';
import 'note_names_edo_generator.dart';
import 'rational_number.dart';
import 'temperament.dart';
import 'temperament_circle_of_fifths.dart';

/// A custom, user-defined, or imported Scala temperament.
///
/// Can represent any microtonal, historical, or non-octave scale defined by
/// exact rational intervals, floating-point cents, or imported .scl files.
class CustomTemperament extends Temperament {
  CustomTemperament({
    required super.name,
    required super.abbreviation,
    required super.description,
    required super.stableId,
    required super.rootNote,
    required List<double> cents,
    List<RationalNumber>? rationalNumbers,
    List<MusicalNote>? notes,
  }) : _cents = List.unmodifiable(cents),
       _rationalNumbers = rationalNumbers != null
           ? List.unmodifiable(rationalNumbers)
           : null,
       _notes = notes != null ? List.unmodifiable(notes) : null,
       assert(cents.isNotEmpty, 'Cents array must not be empty');

  /// Factory constructing a [CustomTemperament] directly from a parsed [ScalaScale].
  factory CustomTemperament.fromScalaScale(
    ScalaScale scale, {
    int stableId = -1,
    MusicalNote? rootNote,
  }) {
    final degreeNotes = scale.scaleDegreeNotes;
    final effectiveRoot =
        rootNote ??
        (degreeNotes != null && degreeNotes.isNotEmpty
            ? degreeNotes.first
            : scale.rootNote);
    final effectiveName = scale.name.trim().isNotEmpty
        ? scale.name.trim()
        : 'Custom Temperament';

    return CustomTemperament(
      name: effectiveName,
      abbreviation: scale.abbreviation.isNotEmpty
          ? scale.abbreviation
          : effectiveName.takeChars(6),
      description: scale.description.isNotEmpty
          ? scale.description
          : effectiveName,
      stableId: stableId,
      rootNote: effectiveRoot,
      cents: scale.fullCents,
      rationalNumbers: scale.fullRationalNumbers,
      notes: degreeNotes,
    );
  }

  final List<double> _cents;
  final List<RationalNumber>? _rationalNumbers;
  final List<MusicalNote>? _notes;

  @override
  int get size => _cents.length - 1;

  @override
  List<double> get cents => _cents;

  @override
  List<double> get ratios =>
      _cents.map((c) => TuningMath.centsToRatio(c)).toList();

  @override
  List<RationalNumber>? get rationalNumbers => _rationalNumbers;

  @override
  TemperamentCircleOfFifths? get circleOfFifths => null;

  @override
  int? get equalOctaveDivision {
    // Check if cents are equally spaced
    if (size <= 0) return null;
    final step = _cents.last / size;
    for (int i = 1; i <= size; i++) {
      final expected = step * i;
      if ((_cents[i] - expected).abs() > 0.05) {
        return null;
      }
    }
    return size;
  }

  late final GeneratedNoteNames? _generatedNames =
      (_notes != null && _notes.length == size)
      ? null
      : NoteNamesEDOGenerator.getNoteNames(size, rootNote: rootNote);

  @override
  List<MusicalNote> get notes {
    final customNotes = _notes;
    if (customNotes != null && customNotes.length == size) {
      return customNotes;
    }
    return _generatedNames?.notes ?? _generateFallbackNotes();
  }

  @override
  int get octaveSwitchIndex {
    final customNotes = _notes;
    if (customNotes != null && customNotes.length == size) {
      final cIdx = customNotes.indexWhere(
        (n) => n.base == BaseNote.c && n.modifier == NoteModifier.none,
      );
      if (cIdx >= 0) return cIdx;
      final anyCIdx = customNotes.indexWhere((n) => n.base == BaseNote.c);
      return anyCIdx >= 0 ? anyCIdx : 0;
    }
    return _generatedNames?.octaveSwitchIndex ?? 0;
  }

  @override
  List<MusicalNote> get possibleRootNotes {
    final customNotes = _notes;
    if (customNotes != null && customNotes.length == size) {
      return customNotes;
    }
    return NoteNamesEDOGenerator.possibleRootNotes(size);
  }

  @override
  Temperament withRootNote(MusicalNote newRootNote) =>
      copyWithRootNote(newRootNote);

  List<MusicalNote> _generateFallbackNotes() {
    return List.generate(size, (i) {
      return MusicalNote(
        base: BaseNote.c,
        modifier: NoteModifier.none,
        octave: rootNote.octave + (i ~/ 7),
        customName: 'Note $i',
      );
    });
  }

  /// Converts this [CustomTemperament] back into an exportable [ScalaScale].
  ScalaScale toScalaScale() {
    final intervals = <ScalaPitchInterval>[];
    final resolvedNotes = notes;
    final rationals = _rationalNumbers;

    for (int i = 1; i <= size; i++) {
      final noteForDeg = resolvedNotes.isNotEmpty
          ? resolvedNotes[i % resolvedNotes.length]
          : null;

      if (rationals != null && i < rationals.length) {
        intervals.add(
          ScalaPitchInterval(
            cents: _cents[i],
            rational: rationals[i],
            note: noteForDeg,
          ),
        );
      } else {
        intervals.add(ScalaPitchInterval(cents: _cents[i], note: noteForDeg));
      }
    }

    return ScalaScale(
      name: name,
      abbreviation: abbreviation,
      description: description,
      stableId: stableId,
      intervals: intervals,
      rootNote: rootNote,
    );
  }

  /// Returns a new [CustomTemperament] rotated to begin on [newRootNote].
  CustomTemperament copyWithRootNote(MusicalNote newRootNote) {
    final currentNotes = _notes;
    List<MusicalNote>? rotatedNotes = currentNotes;
    if (currentNotes != null && currentNotes.length == size) {
      final shift = currentNotes.indexWhere(
        (n) =>
            n.matches(newRootNote, matchEnharmonic: true, ignoreOctave: true),
      );
      if (shift > 0) {
        rotatedNotes = [
          ...currentNotes.sublist(shift),
          ...currentNotes.sublist(0, shift),
        ];
      }
    }
    return CustomTemperament(
      name: name,
      abbreviation: abbreviation,
      description: description,
      stableId: stableId,
      rootNote: newRootNote,
      cents: _cents,
      rationalNumbers: _rationalNumbers,
      notes: rotatedNotes,
    );
  }
}

extension _TakeChars on String {
  String takeChars(int n) => length <= n ? this : substring(0, n);
}
