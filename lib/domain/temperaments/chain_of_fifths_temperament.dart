import '../models/musical_note.dart';
import '../tuning/tuning_math.dart';
import 'chain_of_fifths.dart';
import 'fifth_modification.dart';
import 'note_names_chain_of_fifths_generator.dart';
import 'note_names_edo_generator.dart';
import 'rational_number.dart';
import 'temperament.dart';
import 'temperament_circle_of_fifths.dart';

/// Temperament derived from an explicit sequence of fifth intervals (chain of fifths).
class ChainOfFifthsTemperament extends Temperament {
  ChainOfFifthsTemperament({
    required super.name,
    required super.abbreviation,
    required super.description,
    required super.stableId,
    required super.rootNote,
    required List<FifthModification> fifths,
    required int rootIndex,
    this.uniqueIdentifier = '',
    bool? useChainOfFifthsNoteNames,
  }) : _chain = ChainOfFifths(fifths, rootIndex),
       useChainOfFifthsNoteNames =
           useChainOfFifthsNoteNames ?? (fifths.length + 1 != 12),
       super();

  final ChainOfFifths _chain;
  final String uniqueIdentifier;
  final bool useChainOfFifthsNoteNames;

  @override
  int get size => _chain.size;

  @override
  int? get equalOctaveDivision => null;

  @override
  List<RationalNumber>? get rationalNumbers => null;

  @override
  ChainOfFifths get chainOfFifths => _chain;

  @override
  late final TemperamentCircleOfFifths? circleOfFifths = _buildCircleOfFifths();

  TemperamentCircleOfFifths? _buildCircleOfFifths() {
    if (size != 12 || _chain.fifths.length != 11) return null;
    final closing = _chain.getClosingCircleCorrection();
    FifthModification atStep(int step) {
      final idx = (_chain.rootIndex + step) % 12;
      return idx < _chain.fifths.length ? _chain.fifths[idx] : closing;
    }

    return TemperamentCircleOfFifths(
      cg: atStep(0),
      gd: atStep(1),
      da: atStep(2),
      ae: atStep(3),
      eb: atStep(4),
      bfSharp: atStep(5),
      fSharpCSharp: atStep(6),
      cSharpGSharp: atStep(7),
      gSharpEFlat: atStep(8),
      eFlatBFlat: atStep(9),
      bFlatF: atStep(10),
      fc: atStep(11),
    );
  }

  @override
  late final List<double> ratios = [..._chain.getSortedRatios(), 2.0];

  @override
  late final List<double> cents = ratios.map(TuningMath.ratioToCents).toList();

  late final GeneratedNoteNames _generatedNames = _computeGeneratedNames();

  GeneratedNoteNames _computeGeneratedNames() {
    if (useChainOfFifthsNoteNames) {
      final gen = NoteNamesChainOfFifthsGenerator.getNoteNames(
        _chain,
        rootNote: rootNote,
      );
      if (gen != null) return gen;
    }
    final edoGen = NoteNamesEDOGenerator.getNoteNames(size, rootNote: rootNote);
    if (edoGen != null) return edoGen;
    return GeneratedNoteNames(
      notes: _generateFallbackNotes(),
      octaveSwitchIndex: 0,
    );
  }

  @override
  List<MusicalNote> get notes => _generatedNames.notes;

  @override
  int get octaveSwitchIndex => _generatedNames.octaveSwitchIndex;

  @override
  List<MusicalNote> get possibleRootNotes => useChainOfFifthsNoteNames
      ? NoteNamesChainOfFifthsGenerator.possibleRootNotes()
      : NoteNamesEDOGenerator.possibleRootNotes(size);

  @override
  Temperament withRootNote(MusicalNote newRootNote) {
    return ChainOfFifthsTemperament(
      name: name,
      abbreviation: abbreviation,
      description: description,
      stableId: stableId,
      rootNote: newRootNote,
      fifths: _chain.fifths,
      rootIndex: _chain.rootIndex,
      uniqueIdentifier: uniqueIdentifier,
      useChainOfFifthsNoteNames: useChainOfFifthsNoteNames,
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

  /// Underlying fifths chain configuration.
  ChainOfFifths get chain => _chain;
}
