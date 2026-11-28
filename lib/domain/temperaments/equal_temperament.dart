import 'dart:math' as math;
import '../models/musical_note.dart';
import 'note_names_edo_generator.dart';
import 'rational_number.dart';
import 'temperament.dart';
import 'temperament_circle_of_fifths.dart';

/// Implements Equal Division of the Octave (EDO) temperaments, specifically 12-EDO
/// (standard twelve-tone equal temperament) with support for arbitrary division counts (5 to 72).
class EqualTemperament extends Temperament {
  EqualTemperament({
    required super.name,
    required super.abbreviation,
    required super.description,
    required super.stableId,
    required super.rootNote,
    this.notesPerOctave = 12,
  }) : super();

  /// Standard factory for 12-Tone Equal Temperament (12-EDO).
  factory EqualTemperament.edo12({MusicalNote? rootNote, int stableId = 1}) {
    final root = rootNote ?? const MusicalNote(base: BaseNote.c, octave: 4);
    return EqualTemperament(
      name: '12-Tone Equal Temperament',
      abbreviation: '12-EDO',
      description:
          'Standard modern Western tuning dividing the octave into 12 semitones of exactly 100 cents each.',
      stableId: stableId,
      rootNote: root,
      notesPerOctave: 12,
    );
  }

  /// Factory for arbitrary Equal Division of the Octave (EDO, 5 to 72).
  factory EqualTemperament.edo(
    int notesPerOctave, {
    MusicalNote? rootNote,
    int? stableId,
  }) {
    if (notesPerOctave == 12) {
      return EqualTemperament.edo12(
        rootNote: rootNote,
        stableId: stableId ?? 1,
      );
    }
    final root = rootNote ?? const MusicalNote(base: BaseNote.c, octave: 4);
    final id = stableId ?? (1000 + notesPerOctave);
    return EqualTemperament(
      name: 'Equal temperament $notesPerOctave',
      abbreviation: 'EDO $notesPerOctave',
      description: '$notesPerOctave notes per octave',
      stableId: id,
      rootNote: root,
      notesPerOctave: notesPerOctave,
    );
  }

  /// Number of equal divisions dividing the octave.
  final int notesPerOctave;

  @override
  int get size => notesPerOctave;

  @override
  int? get equalOctaveDivision => notesPerOctave;

  @override
  List<RationalNumber>? get rationalNumbers => null;

  @override
  TemperamentCircleOfFifths? get circleOfFifths =>
      notesPerOctave == 12 ? TemperamentCircleOfFifths.edo12 : null;

  @override
  late final List<double> cents = List<double>.generate(
    notesPerOctave + 1,
    (i) => i * (1200.0 / notesPerOctave),
  );

  @override
  late final List<double> ratios = List<double>.generate(
    notesPerOctave + 1,
    (i) => math.pow(2.0, i / notesPerOctave).toDouble(),
  );

  late final GeneratedNoteNames? _generatedNames =
      NoteNamesEDOGenerator.getNoteNames(notesPerOctave, rootNote: rootNote);

  @override
  List<MusicalNote> get notes =>
      _generatedNames?.notes ?? _generateFallbackNotes();

  @override
  int get octaveSwitchIndex => _generatedNames?.octaveSwitchIndex ?? 0;

  @override
  Temperament withRootNote(MusicalNote newRootNote) {
    return EqualTemperament.edo(
      notesPerOctave,
      rootNote: newRootNote,
      stableId: stableId,
    );
  }

  List<MusicalNote> _generateFallbackNotes() {
    final rootMidi = rootNote.midiNumber;
    return List<MusicalNote>.generate(notesPerOctave, (i) {
      final stepCents = i * (1200.0 / notesPerOctave);
      final approxSemitone = (stepCents / 100.0).round();
      final baseNote = MusicalNote.fromMidiNumber(rootMidi + approxSemitone);
      final centsDev = (stepCents - approxSemitone * 100.0).round();
      final signStr = centsDev > 0 ? '+$centsDev' : '$centsDev';
      final label = centsDev == 0
          ? baseNote.name
          : '${baseNote.base.name.toUpperCase()}${baseNote.modifier.symbol}${baseNote.octave} $signStr¢';
      return MusicalNote(
        base: baseNote.base,
        modifier: baseNote.modifier,
        octave: baseNote.octave,
        enharmonicBase: baseNote.enharmonicBase,
        enharmonicModifier: baseNote.enharmonicModifier,
        customName: label,
      );
    });
  }
}
