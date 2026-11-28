// Copyright 2026 Tuner Project Authors. All rights reserved.
// Use of this source code is governed by a GNU-style license that can be
// found in the LICENSE file.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tuner_flutter/data/preferences/app_preferences.dart';
import 'package:tuner_flutter/domain/models/musical_note.dart';
import 'package:tuner_flutter/domain/models/note_print_options.dart';
import 'package:tuner_flutter/domain/models/tuning_state.dart';
import 'package:tuner_flutter/domain/temperaments/equal_temperament.dart';
import 'package:tuner_flutter/domain/temperaments/predefined_temperament.dart';
import 'package:tuner_flutter/domain/tuning/frequency_to_note_converter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Temperament Support in FrequencyToNoteConverter', () {
    test('12-EDO Equal Temperament baseline', () {
      final converter = FrequencyToNoteConverter(
        referenceFrequency: 440.0,
        referenceMidi: 69,
        temperament: PredefinedTemperaments.edo12(),
      );

      // A4 is reference
      expect(
        converter.noteToFrequency(
          const MusicalNote(base: BaseNote.a, octave: 4),
        ),
        closeTo(440.0, 1e-4),
      );

      // In 12-EDO, C4 is 261.6256 Hz
      final c4 = const MusicalNote(base: BaseNote.c, octave: 4);
      expect(converter.noteToFrequency(c4), closeTo(261.6256, 1e-2));

      // Evaluating 261.63 Hz gives C4 with ~0 cents deviation
      final assessment = converter.evaluatePitch(261.63);
      expect(assessment.target.note.base, equals(BaseNote.c));
      expect(assessment.target.note.octave, equals(4));
      expect(assessment.centsDeviation.abs(), lessThan(1.0));
      expect(assessment.tuningState, equals(TuningState.inTune));
    });

    test('Just Intonation / Pure Tuning has exact harmonic intervals', () {
      final pureTemperament = PredefinedTemperaments.pure();
      final converter = FrequencyToNoteConverter(
        referenceFrequency: 440.0,
        referenceMidi: 69,
        temperament: pureTemperament,
      );

      // In Pure tuning relative to C, A is pure major sixth 5/3 above C.
      // With A4 = 440 Hz, C4 = 440 / (5/3) = 264.0 Hz!
      final c4 = const MusicalNote(base: BaseNote.c, octave: 4);
      final c4Freq = converter.noteToFrequency(c4);
      expect(c4Freq, closeTo(264.0, 1e-2));

      // E4 is pure major third 5/4 above C4 = 264.0 * 1.25 = 330.0 Hz!
      final e4 = const MusicalNote(base: BaseNote.e, octave: 4);
      expect(converter.noteToFrequency(e4), closeTo(330.0, 1e-2));

      // G4 is pure fifth 3/2 above C4 = 264.0 * 1.5 = 396.0 Hz!
      final g4 = const MusicalNote(base: BaseNote.g, octave: 4);
      expect(converter.noteToFrequency(g4), closeTo(396.0, 1e-2));

      // When the microphone detects 264.0 Hz, it must evaluate to C4 with 0 cents deviation!
      final assessment = converter.evaluatePitch(264.0);
      expect(assessment.target.note.base, equals(BaseNote.c));
      expect(assessment.target.note.octave, equals(4));
      expect(assessment.centsDeviation.abs(), lessThan(0.01));
      expect(assessment.tuningState, equals(TuningState.inTune));
    });

    test('Pythagorean Tuning pure fifths (3:2)', () {
      final pythagorean = PredefinedTemperaments.pythagorean();
      final converter = FrequencyToNoteConverter(
        referenceFrequency: 440.0,
        referenceMidi: 69,
        temperament: pythagorean,
      );

      // In Pythagorean tuning, E is a ditone (81/64) above C.
      // D is 9/8 above C.
      final a4 = const MusicalNote(base: BaseNote.a, octave: 4);
      expect(converter.noteToFrequency(a4), closeTo(440.0, 1e-4));

      final assessmentA4 = converter.evaluatePitch(440.0);
      expect(assessmentA4.target.note.base, equals(BaseNote.a));
      expect(assessmentA4.centsDeviation.abs(), lessThan(0.01));
      expect(assessmentA4.tuningState, equals(TuningState.inTune));
    });

    test('19-EDO Equal Temperament supports 19 notes per octave', () {
      final edo19 = EqualTemperament.edo(19);
      final converter = FrequencyToNoteConverter(
        referenceFrequency: 440.0,
        referenceMidi: 69,
        temperament: edo19,
      );

      expect(converter.temperament.size, equals(19));
      expect(converter.scaleFrequencies.length, greaterThan(100));

      final a4 = converter.frequencyToNote(440.0);
      expect(converter.noteToFrequency(a4), closeTo(440.0, 1e-3));
    });
  });

  group('7 Notation Systems and 3 Octave Notations in NotePrintOptions', () {
    const a4 = MusicalNote(base: BaseNote.a, octave: 4);
    const c4 = MusicalNote(base: BaseNote.c, octave: 4);
    const cSharp4 = MusicalNote(
      base: BaseNote.c,
      modifier: NoteModifier.sharp,
      octave: 4,
      enharmonicBase: BaseNote.d,
      enharmonicModifier: NoteModifier.flat,
    );
    const e2 = MusicalNote(base: BaseNote.e, octave: 2);

    test('EDO24 microtonal degrees retain distinct formatted labels', () {
      final converter = FrequencyToNoteConverter(
        temperament: EqualTemperament.edo(24),
      );
      const options = NotePrintOptions();
      final labels = List<String>.generate(
        24,
        (index) => options.formatNote(converter.getNoteOfIndex(index)),
      );

      expect(labels.toSet(), hasLength(24));
      expect(
        labels.any((label) => label.contains('↑') || label.contains('↓')),
        isTrue,
      );
      expect(
        List<String>.generate(
          24,
          (index) => options.formatNote(
            converter.getNoteOfIndex(index),
            withOctave: false,
          ),
        ).toSet(),
        hasLength(24),
      );
    });
    const c1 = MusicalNote(base: BaseNote.c, octave: 1);
    const c6 = MusicalNote(base: BaseNote.c, octave: 6);

    test('1. Standard Notation', () {
      const options = NotePrintOptions(
        notationType: NotationType.standard,
        octaveNotation: OctaveNotation.scientific,
      );

      expect(options.formatNote(a4), equals('A4'));
      expect(options.formatNote(c4), equals('C4'));
      expect(options.formatNote(cSharp4), equals('C♯4'));
      expect(options.formatNote(cSharp4, preferFlat: true), equals('D♭4'));
      expect(options.formatNote(a4, withOctave: false), equals('A'));
    });

    test('2. International Notation', () {
      const options = NotePrintOptions(
        notationType: NotationType.international,
        octaveNotation: OctaveNotation.scientific,
      );

      expect(options.formatNote(a4), equals('A4'));
      expect(
        options.formatNote(const MusicalNote(base: BaseNote.b, octave: 3)),
        equals('B3'),
      );
    });

    test('3. Solfège (Do, Re, Mi, Fa, Sol, La, Si)', () {
      const options = NotePrintOptions(
        notationType: NotationType.solfege,
        octaveNotation: OctaveNotation.scientific,
      );

      expect(options.formatNote(c4), equals('Do4'));
      expect(options.formatNote(a4), equals('La4'));
      expect(options.formatNote(cSharp4), equals('Do♯4'));
      expect(options.formatNote(cSharp4, preferFlat: true), equals('Re♭4'));
      expect(options.formatNote(a4, withOctave: false), equals('La'));
    });

    test('4. Carnatic Indian Notation (Sa, Ri₁, Ri₂, Ga₁, Ga₂, etc.)', () {
      const options = NotePrintOptions(
        notationType: NotationType.carnatic,
        octaveNotation: OctaveNotation.scientific,
      );

      expect(options.formatNote(c4), equals('Sa4'));
      expect(options.formatNote(cSharp4), equals('Ri₁4'));
      expect(options.formatNote(a4), equals('Dha₂4'));
      expect(options.formatNote(c4, withOctave: false), equals('Sa'));
    });

    test('5. Hindustani Indian Notation (Sa, Re₁, Re₂, Ga₁, Ga₂, etc.)', () {
      const options = NotePrintOptions(
        notationType: NotationType.hindustani,
        octaveNotation: OctaveNotation.scientific,
      );

      expect(options.formatNote(c4), equals('Sa4'));
      expect(options.formatNote(cSharp4), equals('Re₁4'));
      expect(options.formatNote(a4), equals('Dha₂4'));
      expect(options.formatNote(c4, withOctave: false), equals('Sa'));
    });

    test('6. Byzantine Liturgical Notation (Νη, Πα, Βου, Γα, Δι, Κε, Ζω)', () {
      const options = NotePrintOptions(
        notationType: NotationType.byzantine,
        octaveNotation: OctaveNotation.scientific,
      );

      expect(options.formatNote(c4), equals('Νη4'));
      expect(options.formatNote(a4), equals('Κε4'));
      expect(options.formatNote(c4, withOctave: false), equals('Νη'));
    });

    test(
      '7. Vietnamese Traditional Notation (Hò, Xự, Xang, Xê, Cống, Líu, Ú)',
      () {
        const options = NotePrintOptions(
          notationType: NotationType.vietnamese,
          octaveNotation: OctaveNotation.scientific,
        );

        expect(options.formatNote(c4), equals('Hò4'));
        expect(options.formatNote(a4), equals('Líu4'));
        expect(options.formatNote(c4, withOctave: false), equals('Hò'));
      },
    );

    test('Octave Representation: Helmholtz', () {
      const helmholtz = NotePrintOptions(
        notationType: NotationType.standard,
        octaveNotation: OctaveNotation.helmholtz,
      );

      expect(helmholtz.formatNote(c1), equals('C,'));
      expect(helmholtz.formatNote(e2), equals('E'));
      expect(
        helmholtz.formatNote(const MusicalNote(base: BaseNote.c, octave: 3)),
        equals('c'),
      );
      expect(helmholtz.formatNote(c4), equals("c'"));
      expect(helmholtz.formatNote(a4), equals("a'"));
      expect(
        helmholtz.formatNote(const MusicalNote(base: BaseNote.c, octave: 5)),
        equals("c''"),
      );
      expect(helmholtz.formatNote(c6), equals('c³'));
    });

    test('Octave Representation: Helmholtz Numbered', () {
      const helmholtzNumbered = NotePrintOptions(
        notationType: NotationType.standard,
        octaveNotation: OctaveNotation.helmholtzNumbered,
      );

      expect(helmholtzNumbered.formatNote(c1), equals('C₁'));
      expect(helmholtzNumbered.formatNote(e2), equals('E'));
      expect(
        helmholtzNumbered.formatNote(
          const MusicalNote(base: BaseNote.c, octave: 3),
        ),
        equals('c'),
      );
      expect(helmholtzNumbered.formatNote(c4), equals('c¹'));
      expect(helmholtzNumbered.formatNote(a4), equals('a¹'));
      expect(helmholtzNumbered.formatNote(c6), equals('c³'));
    });

    test('Parsing from AppPreferences', () {
      final prefs = AppPreferences();
      prefs.setNotationType('Solfège');
      prefs.setOctaveNotation('Helmholtz');

      final options = NotePrintOptions.fromPreferences(prefs);
      expect(options.notationType, equals(NotationType.solfege));
      expect(options.octaveNotation, equals(OctaveNotation.helmholtz));
      expect(options.formatNote(a4), equals("la'"));
    });
  });
}
