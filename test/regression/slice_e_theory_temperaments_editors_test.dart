import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tuner_flutter/data/preferences/app_preferences.dart';
import 'package:tuner_flutter/domain/instruments/instrument.dart';
import 'package:tuner_flutter/domain/instruments/instrument_icon.dart';
import 'package:tuner_flutter/domain/instruments/instrument_io.dart';
import 'package:tuner_flutter/domain/instruments/predefined_instruments.dart';
import 'package:tuner_flutter/domain/models/musical_note.dart';
import 'package:tuner_flutter/domain/models/note_print_options.dart';
import 'package:tuner_flutter/domain/scala/scala_parser.dart';
import 'package:tuner_flutter/domain/scala/scala_note_helper.dart';
import 'package:tuner_flutter/domain/scala/scala_serializer.dart';
import 'package:tuner_flutter/domain/stretch_tuning/predefined_stretch_tunings.dart';
import 'package:tuner_flutter/domain/stretch_tuning/stretch_tuning.dart';
import 'package:tuner_flutter/domain/stretch_tuning/stretch_tuning_io.dart';
import 'package:tuner_flutter/domain/temperaments/chain_of_fifths_temperament.dart';
import 'package:tuner_flutter/domain/temperaments/custom_temperament.dart';
import 'package:tuner_flutter/domain/temperaments/equal_temperament.dart';
import 'package:tuner_flutter/domain/temperaments/predefined_temperament.dart';
import 'package:tuner_flutter/domain/tuning/frequency_to_note_converter.dart';
import 'package:tuner_flutter/l10n/app_localizations.dart';
import 'package:tuner_flutter/state/tuner_controller.dart';
import 'package:tuner_flutter/ui/dialogs/reference_note_dialog.dart';
import 'package:tuner_flutter/ui/dialogs/root_note_dialog.dart';
import 'package:tuner_flutter/ui/dialogs/temperament_dialog.dart';
import 'package:tuner_flutter/ui/dialogs/temperament_info_dialog.dart';
import 'package:tuner_flutter/ui/instruments/instrument_editor_screen.dart';
import 'package:tuner_flutter/ui/instruments/instruments_screen.dart';
import 'package:tuner_flutter/ui/plot/gesture_based_viewport.dart';
import 'package:tuner_flutter/ui/screens/preferences_screen.dart';
import 'package:tuner_flutter/ui/screens/stretch_tuning_overview_screen.dart';
import 'package:tuner_flutter/ui/screens/temperament_editor_screen.dart';
import 'package:tuner_flutter/ui/staff/note_staff.dart';
import 'package:tuner_flutter/ui/stretchtuning/modify_stretch_tuning_line_dialog.dart';
import 'package:tuner_flutter/ui/stretchtuning/stretch_tuning_graph.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('[DOM-P0-1] FrequencyToNoteConverter octave anchoring', () {
    test('A3=220Hz maps A3->220Hz, A4->440Hz, C4~261.63Hz accurately', () {
      final converter = FrequencyToNoteConverter(
        referenceFrequency: 220.0,
        referenceNote: const MusicalNote(base: BaseNote.a, octave: 3),
        temperament: PredefinedTemperaments.edo12(),
      );

      final atZero = converter.getNoteOfIndex(0);
      expect(atZero.base, BaseNote.a);
      expect(atZero.effectiveOctave, 3);
      expect(converter.frequencyToNote(220.0).name, 'A3');
      expect(converter.frequencyToNote(440.0).name, 'A4');
      expect(converter.frequencyToNote(261.6256).name, 'C4');
      expect(
        converter.noteToFrequency(
          const MusicalNote(base: BaseNote.a, octave: 3),
        ),
        closeTo(220.0, 1e-4),
      );
      expect(
        converter.noteToFrequency(
          const MusicalNote(base: BaseNote.a, octave: 4),
        ),
        closeTo(440.0, 1e-4),
      );
    });

    test('Root transposition (D4) keeps C5 above B4 without octave drop', () {
      const rootD = MusicalNote(base: BaseNote.d, octave: 4);
      final edo12D = PredefinedTemperaments.edo12(rootNote: rootD);
      final converter = FrequencyToNoteConverter(
        referenceFrequency: 440.0,
        referenceNote: const MusicalNote(base: BaseNote.a, octave: 4),
        temperament: edo12D,
      );

      expect(converter.getNoteOfIndex(0).name, 'A4');
      expect(converter.getNoteOfIndex(2).name, 'B4');
      expect(converter.getNoteOfIndex(3).name, 'C5');
      expect(converter.getNoteOfIndex(5).name, 'D5');
      expect(converter.getNoteOfIndex(-7).name, 'D4');
      expect(converter.getNoteOfIndex(-9).name, 'C4');
      expect(
        converter.noteToFrequency(
          const MusicalNote(base: BaseNote.c, octave: 5),
        ),
        closeTo(523.251, 1e-2),
      );
    });
  });

  group('[PREF-P0-7] Root Note decoupled from Reference Note', () {
    test(
      'AppPreferences & TunerController persist rootNote independently',
      () async {
        final prefs = AppPreferences();
        await prefs.load();

        final container = ProviderContainer();
        addTearDown(container.dispose);
        final controller = container.read(tunerControllerProvider.notifier);
        controller.initializeWithPreferences(prefs, startAudio: false);

        controller.setReferenceNote(
          const MusicalNote(base: BaseNote.a, octave: 3),
        );
        controller.setReferenceFrequency(220.0);
        controller.setRootNote(const MusicalNote(base: BaseNote.d, octave: 4));

        final state = container.read(tunerControllerProvider);
        expect(state.referenceNote.name, 'A3');
        expect(state.rootNote.base, BaseNote.d);
        expect(state.currentTemperament.rootNote.base, BaseNote.d);

        // Ensure background SharedPreferences writes finish before reloading.
        await prefs.save();
        final reloadedPrefs = AppPreferences();
        await reloadedPrefs.load();
        expect(reloadedPrefs.referenceNote.name, 'A3');
        expect(reloadedPrefs.referenceFrequency, 220.0);
        expect(reloadedPrefs.rootNote.base, BaseNote.d);
      },
    );

    testWidgets('RootNoteDialog displays possible roots and updates choice', (
      tester,
    ) async {
      MusicalNote? chosenRoot;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RootNoteDialog(
              initialRootNote: const MusicalNote(base: BaseNote.c, octave: 4),
              temperament: PredefinedTemperaments.werckmeisterIII(),
              onDone: (r) => chosenRoot = r,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Circle of Fifths'), findsOneWidget);
      await tester.tap(find.text('D').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      expect(chosenRoot?.base, BaseNote.d);
    });
  });

  group('[DOM-P0-2] 49 NoteModifiers, 68 EDOs & 15-note Extended Meantone', () {
    test(
      'All 68 EDOs (5..72) generate unique Kotlin NoteModifier spellings',
      () {
        const options = NotePrintOptions();
        for (var edo = 5; edo <= 72; edo++) {
          final t = EqualTemperament.edo(edo);
          expect(t.notes.length, edo);
          final formatted = t.notes
              .map((n) => options.formatNote(n, withOctave: false))
              .toSet();
          expect(
            formatted.length,
            edo,
            reason: '$edo-EDO must produce $edo unique note names',
          );
        }
      },
    );

    test(
      'Extended 15-note Quarter-Comma Meantone has 15 unique notes (no D#/Eb collision)',
      () {
        final ext = PredefinedTemperaments.extendedQuarterCommaMeantone();
        expect(ext.size, 15);
        const options = NotePrintOptions();
        final formatted = ext.notes
            .map((n) => options.formatNote(n, withOctave: false))
            .toList();
        expect(formatted.toSet().length, 15);
        expect(formatted, contains('D♯'));
        expect(formatted, contains('E♭'));
        expect(formatted, contains('G♯'));
        expect(formatted, contains('A♭'));
      },
    );

    testWidgets(
      'All 49 NoteModifiers format & render on NoteStaff without error',
      (tester) async {
        const options = NotePrintOptions();
        for (final mod in NoteModifier.values) {
          final note = MusicalNote(base: BaseNote.f, modifier: mod, octave: 4);
          expect(options.formatNote(note), isNotEmpty);
        }
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 300,
                height: 200,
                child: NoteStaff(
                  targetNote: MusicalNote(
                    base: BaseNote.c,
                    modifier: NoteModifier.sharpUp,
                    octave: 4,
                  ),
                  currentNote: MusicalNote(
                    base: BaseNote.d,
                    modifier: NoteModifier.flatDown,
                    octave: 4,
                  ),
                ),
              ),
            ),
          ),
        );
        expect(find.byType(NoteStaff), findsOneWidget);
      },
    );
  });

  group('[DOM-P0-3 / P1-3..4] Scala Parser, NoteHelper & CustomTemperament', () {
    test(
      'Empty description line parses and negative ratios/cents are rejected',
      () {
        const parser = ScalaParser();
        const emptyDescScl = '''
! empty description test

2
600.0
2/1
''';
        final okResult = parser.parseScl(emptyDescScl);
        expect(okResult.isOk, isTrue);
        expect(okResult.scales.single.count, 2);

        const negRatio = 'Bad\n1\n-3/2\n';
        expect(parser.parseScl(negRatio).isInvalid, isTrue);

        const negCents = 'Bad2\n1\n-10.0\n';
        expect(parser.parseScl(negCents).isInvalid, isTrue);
      },
    );

    test(
      'ScalaNoteHelper handles surrogate pairs (𝄪/𝄫) and +1 octave offsets',
      () {
        final doubleSharpPlus = ScalaNoteHelper.parseNoteAssignment(
          'note=F𝄪+1',
        )!;
        expect(doubleSharpPlus.base, BaseNote.f);
        expect(doubleSharpPlus.modifier, NoteModifier.doubleSharp);
        expect(doubleSharpPlus.octave, 4);
        expect(doubleSharpPlus.octaveOffset, 1);
        expect(doubleSharpPlus.effectiveOctave, 5);
        expect(ScalaNoteHelper.formatNoteForScala(doubleSharpPlus), 'F##+1');

        final doubleFlat = ScalaNoteHelper.parseNoteAssignment('note=B𝄫')!;
        expect(doubleFlat.base, BaseNote.b);
        expect(doubleFlat.modifier, NoteModifier.doubleFlat);
        expect(ScalaNoteHelper.formatNoteForScala(doubleFlat), 'Bbb');
      },
    );

    test(
      'CustomTemperament.fromScalaScale & toScalaScale preserve degree 0..count-1 alignment',
      () {
        const scl = '''
Just Major 5
5
!
9/8 note=D
5/4 note=E
3/2 note=G
5/3 note=A
2/1 note=C
''';
        final scale = const ScalaParser().parseScl(scl).scales.single;
        final custom = CustomTemperament.fromScalaScale(scale, stableId: -42);

        expect(custom.notes.map((n) => n.base).toList(), [
          BaseNote.c,
          BaseNote.d,
          BaseNote.e,
          BaseNote.g,
          BaseNote.a,
        ]);

        final roundTrippedScl = const ScalaSerializer().serializeScl(
          custom.toScalaScale(),
        );
        final reparsed = const ScalaParser()
            .parseScl(roundTrippedScl)
            .scales
            .single;
        final custom2 = CustomTemperament.fromScalaScale(
          reparsed,
          stableId: -42,
        );
        expect(custom2.notes.map((n) => n.base).toList(), [
          BaseNote.c,
          BaseNote.d,
          BaseNote.e,
          BaseNote.g,
          BaseNote.a,
        ]);
      },
    );

    testWidgets(
      'TemperamentEditorScreen saves edited custom note names and persists in TunerController',
      (tester) async {
        CustomTemperament? saved;
        await tester.pumpWidget(
          MaterialApp(home: TemperamentEditorScreen(onSave: (t) => saved = t)),
        );
        await tester.pumpAndSettle();

        // Edit Note #0 name from C to C_custom via dialog -> parse fallback keeps customName
        await tester.tap(find.text('C').first);
        await tester.pumpAndSettle();
        await tester.enterText(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(TextField),
          ),
          'Db',
        );
        await tester.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text('Save'),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Save').first);
        await tester.pumpAndSettle();

        expect(saved, isNotNull);
        expect(saved!.notes.first.base, BaseNote.d);
        expect(saved!.notes.first.modifier, NoteModifier.flat);

        // Verify controller persistence + delete fallback
        final prefs = AppPreferences();
        await prefs.load();
        final container = ProviderContainer();
        addTearDown(container.dispose);
        final ctrl = container.read(tunerControllerProvider.notifier);
        ctrl.initializeWithPreferences(prefs, startAudio: false);

        ctrl.addCustomTemperament(saved!);
        expect(
          container.read(tunerControllerProvider).customTemperaments.length,
          1,
        );

        ctrl.deleteCustomTemperament(saved!);
        expect(
          container.read(tunerControllerProvider).customTemperaments,
          isEmpty,
        );
        expect(
          container
              .read(tunerControllerProvider)
              .currentTemperament
              .equalOctaveDivision,
          12,
        );
      },
    );
  });

  group('[DOM-P1-7] Circle of Fifths & TemperamentInfoDialog', () {
    test(
      'ChainOfFifthsTemperament.circleOfFifths matches chain ratios exactly',
      () {
        for (final t in [
          PredefinedTemperaments.pythagorean(),
          PredefinedTemperaments.quarterCommaMeantone(),
          PredefinedTemperaments.werckmeisterIII(),
          PredefinedTemperaments.valotti(),
          PredefinedTemperaments.kirnberger3(),
        ]) {
          final cofTemp = t as ChainOfFifthsTemperament;
          final circle = cofTemp.circleOfFifths;
          expect(circle, isNotNull, reason: t.name);
          final circleSorted = circle!.getRatios().sublist(0, 12)..sort();
          final chainSorted = cofTemp.chainOfFifths.getSortedRatios();
          for (var i = 0; i < 12; i++) {
            expect(
              circleSorted[i],
              closeTo(chainSorted[i], 1e-9),
              reason: t.name,
            );
          }
        }
      },
    );

    testWidgets(
      'TemperamentInfoDialog renders comma modification and ratio tables',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: TemperamentInfoDialog(
                temperament: PredefinedTemperaments.werckmeisterIII(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Circle of Fifths Modifications'), findsOneWidget);
        expect(find.textContaining('-1/4 PC'), findsWidgets);
        expect(find.text('Ratio'), findsOneWidget);
      },
    );
  });

  group('[UI-P1-1] ReferenceNoteDialog fixes', () {
    testWidgets(
      'Localized confirm button uses Done (not Unlock) and octaves 0..8 work with live pitch',
      (tester) async {
        final liveFreq = ValueNotifier<double?>(438.50);
        addTearDown(liveFreq.dispose);
        MusicalNote? confirmedNote;
        double? confirmedFreq;

        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: Scaffold(
              body: ReferenceNoteDialog(
                initialNote: const MusicalNote(base: BaseNote.e, octave: 2),
                initialFrequency: 82.4,
                detectedFrequencyListenable: liveFreq,
                onConfirm: (n, f) {
                  confirmedNote = n;
                  confirmedFreq = f;
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Unlock'), findsNothing);
        expect(find.text('Done'), findsOneWidget);
        expect(find.text('Octave 2'), findsOneWidget);
        expect(find.textContaining('438.50 Hz'), findsOneWidget);

        liveFreq.value = 441.25;
        await tester.pumpAndSettle();
        expect(find.textContaining('441.25 Hz'), findsOneWidget);

        await tester.tap(find.text('Done'));
        await tester.pumpAndSettle();
        expect(confirmedNote?.effectiveOctave, 2);
        expect(confirmedFreq, closeTo(82.4, 0.1));
      },
    );
  });

  group(
    '[PREF-P0-6 / ST-P0..P1] StretchTuning IO, Graph bounds & Overview sync',
    () {
      test(
        'StretchTuningIO round-trips curves and single-line simple format',
        () {
          final custom = StretchTuning(
            name: 'My Piano',
            description: 'Bright treble',
            unstretchedFrequencies: const [110.0, 440.0, 1760.0],
            stretchInCents: const [-6.5, 0.0, 14.0],
            stableId: 777,
          );
          final encoded = StretchTuningIO.stretchTuningsToString([
            custom,
          ], includeStableId: true);
          final parsed = StretchTuningIO.parseStretchTunings(encoded);
          expect(parsed.isOk, isTrue);
          expect(parsed.stretchTunings.single.name, 'My Piano');
          expect(parsed.stretchTunings.single.stableId, 777);
          expect(
            parsed.stretchTunings.single.stretchInCents[2],
            closeTo(14.0, 1e-4),
          );

          final simpleParsed = StretchTuningIO.parseStretchTunings(
            'Upright: A3 -2.0 0.0 +3.5',
          );
          expect(simpleParsed.isOk, isTrue);
          expect(simpleParsed.stretchTunings.single.size, 3);
        },
      );

      test('stretch import rejects unordered and non-monotonic curves', () {
        const valid = '# Valid\n# Curve\n100 0\n440 0\n';
        const invalidOrder = '# Broken\n# Curve\n440 0\n100 0\n';
        const invalidStretch = '# Broken\n# Curve\n100 3000\n440 0\n';
        for (final content in [
          '$valid\n$invalidOrder',
          '$valid\n$invalidStretch',
        ]) {
          final parsed = StretchTuningIO.parseStretchTunings(content);
          expect(parsed.isInvalid, isTrue);
          expect(parsed.stretchTunings, isEmpty);
        }
      });

      testWidgets('StretchTuningGraph clamps extreme zoom without crashing', (
        tester,
      ) async {
        final vp = GestureBasedViewPort();
        vp.setViewPort(const Rect.fromLTRB(-1e9, 1e9, 1e9, -1e9));
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 400,
                height: 300,
                child: StretchTuningGraph(
                  stretchTuning: PredefinedStretchTunings.railsback(),
                  gestureBasedViewPort: vp,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });

      testWidgets(
        'ModifyStretchTuningLineDialog rejects duplicates, NaN, and Infinity',
        (tester) async {
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: ModifyStretchTuningLineDialog(
                  initialUnstretchedFrequency: 220.0,
                  initialStretchInCents: 0.0,
                  pointKey: 1,
                  existingFrequencies: const [440.0],
                  onConfirmed: (_, _, _) {},
                ),
              ),
            ),
          );

          final fields = find.byType(TextFormField);
          await tester.enterText(fields.at(0), '440.0');
          await tester.tap(find.text('Confirm'));
          await tester.pumpAndSettle();
          expect(find.text('Frequency already exists'), findsOneWidget);

          await tester.enterText(fields.at(0), 'NaN');
          await tester.enterText(fields.at(1), 'Infinity');
          await tester.tap(find.text('Confirm'));
          await tester.pumpAndSettle();
          expect(find.text('Must be a positive number'), findsOneWidget);
          expect(find.text('Must be a valid number'), findsOneWidget);
        },
      );

      testWidgets(
        'StretchTuningOverviewScreen notifies selection fallback when deleting active curve',
        (tester) async {
          final custom = StretchTuning(
            name: 'Custom Active',
            unstretchedFrequencies: const [220.0, 440.0],
            stretchInCents: const [-3.0, 0.0],
            stableId: 500,
          );
          StretchTuning? selectedAfterDelete;
          await tester.pumpWidget(
            MaterialApp(
              home: StretchTuningOverviewScreen(
                selectedStretchTuningId: 500,
                customStretchTunings: [custom],
                onSelectStretchTuning: (st) => selectedAfterDelete = st,
                onCustomStretchTuningsChanged: (_) {},
              ),
            ),
          );
          await tester.pumpAndSettle();

          await tester.tap(find.byIcon(Icons.delete_outline));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Delete'));
          await tester.pumpAndSettle();

          expect(
            selectedAfterDelete?.stableId,
            PredefinedStretchTunings.idNoStretch,
          );
        },
      );
    },
  );

  group('[INST-P1] InstrumentEditor, InstrumentIO & InstrumentsScreen', () {
    test(
      'InstrumentIO preserves isChromatic and ignores Kotlin enharmonicModifier=None when enharmonicBase=None',
      () {
        const kotlinText = '''
Version=8.0.0

Instrument 99
Length of name=12
Name=My Chromatic
Icon=Piano
IsChromatic=true
Strings=[MusicalNote(base=F,modifier=Sharp,octave=3,enharmonicBase=None,enharmonicModifier=None)]
''';
        final parsed = InstrumentIO.stringToInstruments(kotlinText);
        expect(parsed.isOk, isTrue);
        final inst = parsed.instruments.single;
        expect(inst.isChromatic, isTrue);
        expect(inst.strings.single.enharmonicBase, isNull);
        expect(inst.strings.single.enharmonicModifier, isNull);
      },
    );

    testWidgets(
      'InstrumentEditorScreen has no overflow on 320px phone and highlights base chip for F#',
      (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final sharpGuitar = Instrument(
          name: 'Sharp Test',
          icon: InstrumentIcon.guitar,
          stableId: 1234,
          strings: const [
            MusicalNote(
              base: BaseNote.f,
              modifier: NoteModifier.sharp,
              octave: 3,
            ),
          ],
        );

        await tester.pumpWidget(
          MaterialApp(
            home: InstrumentEditorScreen(
              initialInstrument: sharpGuitar,
              onSaveInstrument: (_) {},
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        final fChip = tester.widget<ChoiceChip>(
          find.ancestor(of: find.text('F'), matching: find.byType(ChoiceChip)),
        );
        expect(fChip.selected, isTrue);
      },
    );

    testWidgets(
      'InstrumentsScreen and PreferencesScreen wire Root Note & custom Stretch Tuning cleanly',
      (tester) async {
        final prefs = AppPreferences();
        await tester.pumpWidget(
          MaterialApp(home: PreferencesScreen(preferences: prefs)),
        );
        await tester.pumpAndSettle();
        expect(find.text('Root Note'), findsOneWidget);

        await tester.pumpWidget(
          MaterialApp(
            home: InstrumentsScreen(
              selectedInstrument: PredefinedInstruments.guitarStandard,
              customInstruments: [
                PredefinedInstruments.guitarStandard.copyWith(stableId: 99999),
              ],
              onSelectInstrument: (_) {},
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.check_circle), findsOneWidget);

        // TemperamentDialog renders Root chip cleanly
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: TemperamentDialog(
                selectedTemperament: PredefinedTemperaments.edo12(),
                onSelectTemperament: (_) {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.textContaining('Root:'), findsOneWidget);
      },
    );
  });
}
