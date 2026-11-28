import 'dart:math' as math;
import '../models/musical_note.dart';
import '../models/tuning_state.dart';
import '../models/tuning_target.dart';
import '../stretch_tuning/stretch_tuning.dart';
import '../temperaments/predefined_temperament.dart';
import '../temperaments/temperament.dart';
import 'musical_scale_frequencies.dart';
import 'tuning_math.dart';

/// Comprehensive evaluation result of an acoustic pitch against a target note.
class PitchAssessment {
  const PitchAssessment({
    required this.target,
    required this.actualFrequency,
    required this.centsDeviation,
    required this.tuningState,
  });

  /// The target note and its nominal tuning frequency.
  final TuningTarget target;

  /// The measured acoustic frequency in Hertz.
  final double actualFrequency;

  /// The signed cent deviation relative to the target note.
  final double centsDeviation;

  /// Discrete tuning status (inTune, tooLow, tooHigh, or unknown).
  final TuningState tuningState;

  /// Whether the current pitch is considered successfully in-tune.
  bool get isInTune => tuningState == TuningState.inTune;

  @override
  String toString() =>
      'PitchAssessment(${target.note.name}, dev: ${centsDeviation.toStringAsFixed(1)}c, state: ${tuningState.name})';
}

/// Bidirectional converter between continuous acoustic frequencies and musical notes,
/// supporting arbitrary [Temperament] scales (12-EDO, 5~72 EDO, historical meantone,
/// Pythagorean, Just Intonation, Werckmeister, etc.), optional [StretchTuning] Railsback
/// curves, customizable reference pitch (A4), cent deviation metrics, and hysteresis
/// note stabilization.
class FrequencyToNoteConverter {
  FrequencyToNoteConverter({
    this.referenceFrequency = 440.0,
    int? referenceMidi,
    MusicalNote? referenceNote,
    this.toleranceInCents = 3.0,
    this.frequencyMin = 16.0,
    this.frequencyMax = 20000.0,
    this.hysteresisRatio = 0.6,
    this.minimumHysteresisCents = 20.0,
    Temperament? temperament,
    this.stretchTuning,
  }) : referenceNote =
           referenceNote ?? MusicalNote.fromMidiNumber(referenceMidi ?? 69),
       referenceMidi = referenceMidi ?? referenceNote?.midiNumber ?? 69,
       temperament = temperament ?? PredefinedTemperaments.edo12() {
    if (referenceFrequency <= 0.0) {
      throw ArgumentError('Reference frequency must be positive');
    }
    _rebuildScale();
  }

  /// Reference pitch standard (default 440.0 Hz for concert A4).
  final double referenceFrequency;

  /// Reference MIDI note number (default 69 for A4).
  final int referenceMidi;

  /// Reference musical note representation.
  final MusicalNote referenceNote;

  /// Cent tolerance for classifying a pitch as in-tune (typically 3.0 to 5.0 cents).
  final double toleranceInCents;

  /// Measurable lower frequency bound in Hertz.
  final double frequencyMin;

  /// Measurable upper frequency bound in Hertz.
  final double frequencyMax;

  /// Hysteresis ratio (0.5 = neutral, 0.6 = biased towards previous note).
  final double hysteresisRatio;

  /// Minimum cent boundary required before abandoning a previously locked target.
  final double minimumHysteresisCents;

  /// Active musical temperament tuning system.
  final Temperament temperament;

  /// Optional acoustic stretch tuning curve (e.g. Railsback curve).
  final StretchTuning? stretchTuning;

  late MusicalScaleFrequencies _scaleFrequencies;
  late int _referenceIndexWithinOctave;
  late int _referenceBaseOctave;

  int _templateCycleOffset(int localIndex) {
    final notes = temperament.notes;
    if (notes.isEmpty) return 0;
    return notes[localIndex].octave - notes.first.octave;
  }

  void _rebuildScale() {
    _referenceIndexWithinOctave = _findReferenceIndexWithinOctave();
    final refTemplate = temperament.notes[_referenceIndexWithinOctave];
    final refTemplateOffset = _matchedOffsetFor(refTemplate, referenceNote);
    final refRawOctave = referenceNote.effectiveOctave - refTemplateOffset;
    _referenceBaseOctave =
        refRawOctave - _templateCycleOffset(_referenceIndexWithinOctave);

    double Function(double)? stretchFn;
    if (stretchTuning != null && !stretchTuning!.isEmpty) {
      stretchFn = (f) =>
          stretchTuning!.getStretchedFrequency(f, referenceFrequency);
    }

    _scaleFrequencies = MusicalScaleFrequencies.create(
      cents: temperament.cents,
      referenceIndexWithinOctave: _referenceIndexWithinOctave,
      referenceFrequency: referenceFrequency,
      frequencyMin: frequencyMin,
      frequencyMax: frequencyMax,
      stretchFunction: stretchFn,
    );
  }

  int _matchedOffsetFor(MusicalNote template, MusicalNote query) {
    if (template.base == query.base && template.modifier == query.modifier) {
      return template.octaveOffset;
    }
    if (template.enharmonicBase != null &&
        template.enharmonicBase == query.base &&
        (template.enharmonicModifier ?? NoteModifier.none) == query.modifier) {
      return template.enharmonicOctaveOffset;
    }
    if (query.enharmonicBase != null &&
        template.base == query.enharmonicBase &&
        template.modifier == (query.enharmonicModifier ?? NoteModifier.none)) {
      return template.octaveOffset;
    }
    if (template.enharmonicBase != null &&
        query.enharmonicBase != null &&
        template.enharmonicBase == query.enharmonicBase &&
        (template.enharmonicModifier ?? NoteModifier.none) ==
            (query.enharmonicModifier ?? NoteModifier.none)) {
      return template.enharmonicOctaveOffset;
    }
    return 0;
  }

  int _findReferenceIndexWithinOctave() {
    // 1. Direct match on base and modifier
    for (int i = 0; i < temperament.notes.length; i++) {
      final n = temperament.notes[i];
      if (n.base == referenceNote.base &&
          n.modifier == referenceNote.modifier) {
        return i;
      }
    }
    // 2. Enharmonic match
    for (int i = 0; i < temperament.notes.length; i++) {
      if (temperament.notes[i].matches(
        referenceNote,
        matchEnharmonic: true,
        ignoreOctave: true,
      )) {
        return i;
      }
    }
    // 3. 12-tone fallback
    if (temperament.size == 12) {
      final semitones =
          (referenceNote.midiNumber - temperament.rootNote.midiNumber) % 12;
      final idx = semitones < 0 ? semitones + 12 : semitones;
      if (idx < temperament.notes.length) return idx;
    }
    return 0;
  }

  /// Converts a note index relative to the reference note into a [MusicalNote].
  MusicalNote getNoteOfIndex(int noteIndex, {bool preferSharp = true}) {
    final n = temperament.size;
    final globalIndex = noteIndex + _referenceIndexWithinOctave;
    var localIndex = globalIndex % n;
    var octaveShift = (globalIndex / n).floor();
    if (localIndex < 0) {
      localIndex += n;
      octaveShift -= 1;
    }

    var targetOctave =
        _referenceBaseOctave + octaveShift + _templateCycleOffset(localIndex);

    final template = temperament.notes[localIndex];
    final isSharpSide =
        template.modifier.semitoneOffset > 0 ||
        (template.modifier.semitoneOffset == 0 &&
            template.modifier.arrowOffset > 0);
    final isFlatSide =
        template.modifier.semitoneOffset < 0 ||
        (template.modifier.semitoneOffset == 0 &&
            template.modifier.arrowOffset < 0);
    final shouldSwap =
        template.enharmonicBase != null &&
        ((!preferSharp && isSharpSide) || (preferSharp && isFlatSide));

    final effectiveOffset = shouldSwap
        ? template.enharmonicOctaveOffset
        : template.octaveOffset;
    final printedOctave = targetOctave + effectiveOffset;
    final custom = template.customName?.replaceFirstMapped(
      RegExp(r'^([A-G][♯♭𝄪𝄫↑↓#b]?)-?\d+'),
      (match) => '${match.group(1)}$printedOctave',
    );

    if (shouldSwap) {
      return MusicalNote(
        base: template.enharmonicBase!,
        modifier: template.enharmonicModifier ?? NoteModifier.none,
        octave: targetOctave,
        octaveOffset: template.enharmonicOctaveOffset,
        enharmonicBase: template.base,
        enharmonicModifier: template.modifier,
        enharmonicOctaveOffset: template.octaveOffset,
        customName: custom,
      );
    }

    return MusicalNote(
      base: template.base,
      modifier: template.modifier,
      octave: targetOctave,
      octaveOffset: template.octaveOffset,
      enharmonicBase: template.enharmonicBase,
      enharmonicModifier: template.enharmonicModifier,
      enharmonicOctaveOffset: template.enharmonicOctaveOffset,
      customName: custom,
    );
  }

  /// Finds the discrete note index relative to reference note corresponding to [note].
  int? getNoteIndex(MusicalNote note) {
    final n = temperament.size;
    int matchIdx = -1;
    if (note.customName != null) {
      String withoutOctave(String name) => name.replaceFirstMapped(
        RegExp(r'^([A-G][♯♭𝄪𝄫↑↓#b]?)-?\d+'),
        (match) => match.group(1)!,
      );

      final stripped = withoutOctave(note.customName!);
      matchIdx = temperament.notes.indexWhere((t) {
        if (t.customName == null) return false;
        final tStripped = withoutOctave(t.customName!);
        return tStripped == stripped;
      });
    }
    if (matchIdx == -1) {
      for (int i = 0; i < temperament.notes.length; i++) {
        final t = temperament.notes[i];
        if (t.base == note.base && t.modifier == note.modifier) {
          matchIdx = i;
          break;
        }
      }
    }
    if (matchIdx == -1) {
      for (int i = 0; i < temperament.notes.length; i++) {
        if (temperament.notes[i].matches(
          note,
          matchEnharmonic: true,
          ignoreOctave: true,
        )) {
          matchIdx = i;
          break;
        }
      }
    }
    if (matchIdx == -1 && n == 12) {
      final semi = (note.midiNumber - temperament.rootNote.midiNumber) % 12;
      matchIdx = semi < 0 ? semi + 12 : semi;
    }
    if (matchIdx == -1) return null;

    final template = temperament.notes[matchIdx];
    final templateOffset = _matchedOffsetFor(template, note);
    final rawOctave = note.effectiveOctave - templateOffset;
    final cycleBaseOctave = rawOctave - _templateCycleOffset(matchIdx);
    final octaveDiff = cycleBaseOctave - _referenceBaseOctave;
    return octaveDiff * n + matchIdx - _referenceIndexWithinOctave;
  }

  /// Converts a frequency in Hz to a continuous MIDI note number.
  ///
  /// Formula: `referenceMidi + 12 * log2(frequency / referenceFrequency)`
  double frequencyToMidi(double frequency) {
    if (frequency <= 0.0 || frequency.isNaN) return double.nan;
    return referenceMidi +
        (12.0 * math.log(frequency / referenceFrequency) / TuningMath.ln2);
  }

  /// Converts a continuous MIDI note number to its exact frequency in Hz.
  ///
  /// Formula: `referenceFrequency * 2^((midiNumber - referenceMidi) / 12)`
  double midiToFrequency(double midiNumber) {
    if (midiNumber.isNaN) return double.nan;
    return referenceFrequency *
        math.pow(2.0, (midiNumber - referenceMidi) / 12.0);
  }

  /// Converts a [MusicalNote] to its nominal frequency in Hz under the active temperament.
  double noteToFrequency(MusicalNote note) {
    final idx = getNoteIndex(note);
    if (idx != null) {
      return _scaleFrequencies[idx];
    }
    return midiToFrequency(note.midiNumber.toDouble());
  }

  /// Converts a frequency to the closest discrete [MusicalNote] (unbiased, without hysteresis).
  MusicalNote frequencyToNote(double frequency, {bool preferSharp = true}) {
    if (frequency <= 0.0 || frequency.isNaN) {
      return referenceNote;
    }
    final idx = _scaleFrequencies.getClosestFrequencyIndex(frequency);
    return getNoteOfIndex(idx, preferSharp: preferSharp);
  }

  /// Calculates the signed cent deviation of [actualFrequency] relative to [targetFrequency].
  double centsDeviation(double actualFrequency, double targetFrequency) {
    return TuningMath.centsDeviation(actualFrequency, targetFrequency);
  }

  /// Evaluates the discrete [TuningState] for a given [centsDeviation] and optional [tolerance].
  TuningState determineTuningState(double centsDeviation, {double? tolerance}) {
    if (centsDeviation.isNaN || centsDeviation.isInfinite) {
      return TuningState.unknown;
    }
    final tol = tolerance ?? toleranceInCents;
    if (centsDeviation.abs() <= tol) {
      return TuningState.inTune;
    } else if (centsDeviation < -tol) {
      return TuningState.tooLow;
    } else {
      return TuningState.tooHigh;
    }
  }

  /// Detects the target note with hysteresis stabilization against pitch jitter.
  ///
  /// If [previousTarget] is provided, the converter prioritizes maintaining [previousTarget]
  /// unless the frequency departs significantly past the halfway mark (controlled by [hysteresisRatio]).
  TuningTarget detectTarget(
    double frequency, {
    MusicalNote? previousTarget,
    double? customTolerance,
    bool preferSharp = true,
  }) {
    if (frequency <= 0.0 || frequency.isNaN) {
      return TuningTarget(note: referenceNote, frequency: referenceFrequency);
    }

    if (previousTarget != null) {
      final prevIndex = getNoteIndex(previousTarget);
      if (prevIndex != null) {
        final prevFreq = _scaleFrequencies[prevIndex];
        final lowerTargetFreq = _scaleFrequencies[prevIndex - 1];
        final upperTargetFreq = _scaleFrequencies[prevIndex + 1];

        final tol = customTolerance ?? toleranceInCents;

        // Deviation-based boundaries: hysteresisRatio (e.g. 0.6) into adjacent scale intervals
        final lowerRatio = math
            .pow(lowerTargetFreq / prevFreq, hysteresisRatio)
            .toDouble();
        final upperRatio = math
            .pow(upperTargetFreq / prevFreq, hysteresisRatio)
            .toDouble();
        final lowerFreqDev = prevFreq * lowerRatio;
        final upperFreqDev = prevFreq * upperRatio;

        // Cent-based boundaries (guarded by tolerance to prevent overlapping)
        final centsToLowerBound =
            TuningMath.ratioToCents(prevFreq / lowerTargetFreq) - tol;
        final centsToUpperBound =
            TuningMath.ratioToCents(upperTargetFreq / prevFreq) - tol;

        final lowerFreqCent =
            prevFreq /
            TuningMath.centsToRatio(
              math.min(minimumHysteresisCents, centsToLowerBound),
            );
        final upperFreqCent =
            prevFreq *
            TuningMath.centsToRatio(
              math.min(minimumHysteresisCents, centsToUpperBound),
            );

        final minAllowedFreq = math.min(lowerFreqDev, lowerFreqCent);
        final maxAllowedFreq = math.max(upperFreqDev, upperFreqCent);

        if (frequency >= minAllowedFreq && frequency <= maxAllowedFreq) {
          return TuningTarget(note: previousTarget, frequency: prevFreq);
        }
      }
    }

    // Unbiased nearest note selection
    final closestIdx = _scaleFrequencies.getClosestFrequencyIndex(frequency);
    final targetNote = getNoteOfIndex(closestIdx, preferSharp: preferSharp);
    final targetFreq = _scaleFrequencies[closestIdx];
    return TuningTarget(note: targetNote, frequency: targetFreq);
  }

  /// Evaluates an input [frequency] fully into a [PitchAssessment].
  PitchAssessment evaluatePitch(
    double frequency, {
    MusicalNote? previousTarget,
    double? customTolerance,
    bool preferSharp = true,
  }) {
    if (frequency <= 0.0 || frequency.isNaN) {
      return PitchAssessment(
        target: TuningTarget(
          note: referenceNote,
          frequency: referenceFrequency,
        ),
        actualFrequency: 0.0,
        centsDeviation: double.nan,
        tuningState: TuningState.unknown,
      );
    }

    final target = detectTarget(
      frequency,
      previousTarget: previousTarget,
      customTolerance: customTolerance,
      preferSharp: preferSharp,
    );

    final deviation = centsDeviation(frequency, target.frequency);
    final state = determineTuningState(deviation, tolerance: customTolerance);

    return PitchAssessment(
      target: target,
      actualFrequency: frequency,
      centsDeviation: deviation,
      tuningState: state,
    );
  }

  /// Underlying discrete frequency scale table.
  MusicalScaleFrequencies get scaleFrequencies => _scaleFrequencies;
}
