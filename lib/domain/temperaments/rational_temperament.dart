import '../models/musical_note.dart';
import '../tuning/tuning_math.dart';
import 'note_names_edo_generator.dart';
import 'rational_number.dart';
import 'temperament.dart';
import 'temperament_circle_of_fifths.dart';

/// Temperament defined explicitly by integer harmonic ratios (Rational Numbers),
/// commonly used for Just Intonation and harmonic monochord scales.
class RationalTemperament extends Temperament {
  RationalTemperament({
    required super.name,
    required super.abbreviation,
    required super.description,
    required super.stableId,
    required super.rootNote,
    required List<RationalNumber> rationalNumbers,
    this.uniqueIdentifier = '',
  }) : _rationalNumbers = List.unmodifiable(rationalNumbers),
       super() {
    if (rationalNumbers.length < 2) {
      throw ArgumentError(
        'Rational numbers list must have at least 2 entries (including octave)',
      );
    }
  }

  final List<RationalNumber> _rationalNumbers;
  final String uniqueIdentifier;

  @override
  int get size => _rationalNumbers.length - 1;

  @override
  int? get equalOctaveDivision => null;

  @override
  List<RationalNumber> get rationalNumbers => _rationalNumbers;

  @override
  TemperamentCircleOfFifths? get circleOfFifths => null;

  @override
  late final List<double> ratios = _rationalNumbers
      .map((r) => r.toDouble())
      .toList();

  @override
  late final List<double> cents = ratios.map(TuningMath.ratioToCents).toList();

  late final GeneratedNoteNames? _generatedNames =
      NoteNamesEDOGenerator.getNoteNames(size, rootNote: rootNote);

  @override
  List<MusicalNote> get notes =>
      _generatedNames?.notes ?? _generateFallbackNotes();

  @override
  int get octaveSwitchIndex => _generatedNames?.octaveSwitchIndex ?? 0;

  @override
  Temperament withRootNote(MusicalNote newRootNote) {
    return RationalTemperament(
      name: name,
      abbreviation: abbreviation,
      description: description,
      stableId: stableId,
      rootNote: newRootNote,
      rationalNumbers: _rationalNumbers,
      uniqueIdentifier: uniqueIdentifier,
    );
  }

  List<MusicalNote> _generateFallbackNotes() {
    final rootMidi = rootNote.midiNumber;
    return List<MusicalNote>.generate(size, (i) {
      final semitoneEstimate = (cents[i] / 100.0).round();
      final note = MusicalNote.fromMidiNumber(rootMidi + semitoneEstimate);
      final centOffset = (cents[i] - semitoneEstimate * 100.0).round();
      final offsetLabel = centOffset > 0 ? '+$centOffset' : '$centOffset';
      return MusicalNote(
        base: note.base,
        modifier: note.modifier,
        octave: note.octave,
        enharmonicBase: note.enharmonicBase,
        enharmonicModifier: note.enharmonicModifier,
        customName: centOffset == 0
            ? note.name
            : '${note.base.name.toUpperCase()}${note.modifier.symbol}${note.octave} $offsetLabel¢',
      );
    });
  }
}
