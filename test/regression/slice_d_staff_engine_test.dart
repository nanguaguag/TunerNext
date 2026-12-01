import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tuner_flutter/core/theme/tuner_theme.dart';
import 'package:tuner_flutter/data/preferences/app_preferences.dart';
import 'package:tuner_flutter/domain/instruments/predefined_instruments.dart';
import 'package:tuner_flutter/domain/models/musical_note.dart';
import 'package:tuner_flutter/domain/models/note_print_options.dart';
import 'package:tuner_flutter/domain/models/tuning_state.dart';
import 'package:tuner_flutter/state/tuner_controller.dart';
import 'package:tuner_flutter/ui/screens/instrument_tuner_screen.dart';
import 'package:tuner_flutter/ui/staff/note_staff.dart';
import 'package:tuner_flutter/ui/staff/note_staff_painter.dart';
import 'package:tuner_flutter/ui/staff/staff_models.dart';
import 'package:tuner_flutter/ui/staff/svg_path_parser.dart';

class _RecordedLine {
  const _RecordedLine(this.p1, this.p2);

  final Offset p1;
  final Offset p2;
}

class _SpyCanvas extends Fake implements Canvas {
  final List<_RecordedLine> lines = [];

  @override
  void save() {}

  @override
  void restore() {}

  @override
  void clipRRect(RRect rrect, {bool doAntiAlias = true}) {}

  @override
  void translate(double dx, double dy) {}

  @override
  void scale(double sx, [double? sy]) {}

  @override
  void transform(Float64List matrix4) {}

  @override
  void drawRRect(RRect rrect, Paint paint) {}

  @override
  void drawPath(Path path, Paint paint) {}

  @override
  void drawOval(Rect rect, Paint paint) {}

  @override
  void drawLine(Offset p1, Offset p2, Paint paint) {
    lines.add(_RecordedLine(p1, p2));
  }

  @override
  void drawParagraph(ui.Paragraph paragraph, Offset offset) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Slice D: Staff Engine Fixes', () {
    test('staff position follows the sounding octave offset', () {
      const offsetC = MusicalNote(base: BaseNote.c, octave: 4, octaveOffset: 1);
      const c5 = MusicalNote(base: BaseNote.c, octave: 5);
      expect(offsetC.effectiveOctave, c5.effectiveOctave);
      expect(staffPosition(offsetC), staffPosition(c5));
    });

    test(
      'STAFF-P0-2: SvgPathParser terminates cleanly on numbers trailing Z/z',
      () {
        final path = SvgPathParser.parse(
          'M 0 0 L 10 10 Z 5 6 M 1 1 L 2 2 z 99',
        );
        final bounds = path.getBounds();
        expect(bounds.width, closeTo(10.0, 0.01));
        expect(bounds.height, closeTo(10.0, 0.01));
      },
    );

    test(
      'STAFF-P0-1 & preferFlat & C/B boundary: spellNote preserves MIDI and positions re-spelled note accurately',
      () {
        // C#4 with 5 flats key signature (Bb Eb Ab Db Gb) -> spelled as D♭4 with NO accidental & staffPosition 29 (not C#4=28)
        const cSharp4 = MusicalNote(
          base: BaseNote.c,
          modifier: NoteModifier.sharp,
          octave: 4,
          enharmonicBase: BaseNote.d,
          enharmonicModifier: NoteModifier.flat,
        );
        final spelledFlat = spellNote(cSharp4, keySignature: -5);
        expect(spelledFlat.note.base, BaseNote.d);
        expect(spelledFlat.note.modifier, NoteModifier.flat);
        expect(spelledFlat.showAccidental, isFalse);
        expect(staffPosition(spelledFlat.note), 29);
        expect(
          const NotePrintOptions().formatNote(
            spelledFlat.note,
            preserveSpelling: true,
          ),
          startsWith('D♭'),
        );

        // Under -2 flats (Bb Eb), Db4 is still preferred over C#4, with flat accidental shown
        final spelledTwoFlats = spellNote(cSharp4, keySignature: -2);
        expect(spelledTwoFlats.note.base, BaseNote.d);
        expect(spelledTwoFlats.showAccidental, isTrue);

        // preferFlat=false on an already-flat Eb4 flips to D#4; preferFlat=true keeps Eb4
        const eFlat4 = MusicalNote(
          base: BaseNote.e,
          modifier: NoteModifier.flat,
          octave: 4,
          enharmonicBase: BaseNote.d,
          enharmonicModifier: NoteModifier.sharp,
        );
        expect(spellNote(eFlat4, preferFlat: true).note.base, BaseNote.e);
        expect(spellNote(eFlat4, preferFlat: false).note.base, BaseNote.d);

        // C/B octave boundary crossing: C4 <-> B#3, B3 <-> Cb4
        const c4 = MusicalNote(
          base: BaseNote.c,
          octave: 4,
          enharmonicBase: BaseNote.b,
          enharmonicModifier: NoteModifier.sharp,
        );
        final c4Enh = spellNote(c4, useEnharmonic: true).note;
        expect(c4Enh.base, BaseNote.b);
        expect(c4Enh.modifier, NoteModifier.sharp);
        expect(c4Enh.octave, 3);
        expect(c4Enh.midiNumber, c4.midiNumber);

        const b3 = MusicalNote(
          base: BaseNote.b,
          octave: 3,
          enharmonicBase: BaseNote.c,
          enharmonicModifier: NoteModifier.flat,
        );
        final b3Enh = spellNote(b3, useEnharmonic: true).note;
        expect(b3Enh.base, BaseNote.c);
        expect(b3Enh.modifier, NoteModifier.flat);
        expect(b3Enh.octave, 4);
        expect(b3Enh.midiNumber, b3.midiNumber);
      },
    );

    test(
      'STAFF-P1-2: Ledger lines are drawn independently per target and current column',
      () {
        // C6 (needs A5=40, C6=42) on target (left), C4 (needs C4=28) on current (right)
        final painter = NoteStaffPainter(
          targetNote: const MusicalNote(base: BaseNote.c, octave: 6),
          currentNote: const MusicalNote(base: BaseNote.c, octave: 4),
          tuningState: TuningState.inTune,
          staffClef: StaffClef.treble,
          staffColor: Colors.black,
          inTuneColor: Colors.green,
          outOfTuneColor: Colors.red,
          unknownTuningColor: Colors.grey,
          borderColor: Colors.black26,
        );

        final spy = _SpyCanvas();
        const size = Size(400, 200);
        painter.paint(spy, size);

        // Identify short horizontal ledger lines (length < 40 px) vs full staff lines (> 200 px)
        final ledgers = spy.lines
            .where(
              (l) =>
                  (l.p1.dy - l.p2.dy).abs() < 0.01 &&
                  (l.p2.dx - l.p1.dx).abs() < 40.0,
            )
            .toList();

        // Exactly 3 ledger lines total (A5 & C6 on left + C4 on right), NOT 6 union lines!
        expect(ledgers.length, 3);
        final leftColumnLedgers = ledgers.where((l) => l.p2.dx < 230).toList();
        final rightColumnLedgers = ledgers.where((l) => l.p1.dx > 230).toList();
        expect(leftColumnLedgers.length, 2); // C6 above staff
        expect(rightColumnLedgers.length, 1); // C4 below staff
      },
    );

    test(
      'NoteStaffPainter caches Gonville paths statically and completes shouldRepaint',
      () {
        final p1 = NoteStaffPainter(
          targetNote: const MusicalNote(base: BaseNote.a, octave: 4),
          tuningState: TuningState.inTune,
          staffClef: StaffClef.treble,
          preferFlat: false,
          temperamentSize: 12,
          borderRadius: 8.0,
          staffColor: Colors.black,
          inTuneColor: Colors.green,
          outOfTuneColor: Colors.red,
          unknownTuningColor: Colors.grey,
          borderColor: Colors.black26,
        );
        final p2 = NoteStaffPainter(
          targetNote: const MusicalNote(base: BaseNote.a, octave: 4),
          tuningState: TuningState.inTune,
          staffClef: StaffClef.treble,
          preferFlat: true,
          temperamentSize: 12,
          borderRadius: 8.0,
          staffColor: Colors.black,
          inTuneColor: Colors.green,
          outOfTuneColor: Colors.red,
          unknownTuningColor: Colors.grey,
          borderColor: Colors.black26,
        );
        final p3 = NoteStaffPainter(
          targetNote: const MusicalNote(base: BaseNote.a, octave: 4),
          tuningState: TuningState.inTune,
          staffClef: StaffClef.treble,
          preferFlat: false,
          temperamentSize: 31,
          borderRadius: 12.0,
          notePrintOptions: const NotePrintOptions(
            notationType: NotationType.solfege,
          ),
          staffColor: Colors.black,
          inTuneColor: Colors.green,
          outOfTuneColor: Colors.red,
          unknownTuningColor: Colors.grey,
          borderColor: Colors.black26,
        );

        expect(p2.shouldRepaint(p1), isTrue);
        expect(p3.shouldRepaint(p1), isTrue);
        expect(p1.shouldRepaint(p1), isFalse);
        expect(
          NoteStaffPainter.cachedTrebleClefPath.getBounds().isEmpty,
          isFalse,
        );
        expect(
          NoteStaffPainter.cachedBassClefPath.getBounds().isEmpty,
          isFalse,
        );

        // Per-note octaveMark with extreme contrast (C4 target + C8 current) paints without crash
        final extremePainter = NoteStaffPainter(
          targetNote: const MusicalNote(base: BaseNote.c, octave: 4),
          currentNote: const MusicalNote(base: BaseNote.c, octave: 8),
          tuningState: TuningState.tooHigh,
          staffClef: StaffClef.treble,
          staffColor: Colors.black,
          inTuneColor: Colors.green,
          outOfTuneColor: Colors.red,
          unknownTuningColor: Colors.grey,
          borderColor: Colors.black26,
        );
        final spy = _SpyCanvas();
        extremePainter.paint(spy, const Size(420, 220));
        expect(spy.lines, isNotEmpty);
      },
    );

    testWidgets(
      'STAFF-P1-3..5: NoteStaff uses vector clef icon (never Icons.music_note) and hides key signature buttons for non-12 EDO',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: TunerTheme.light(),
            home: Scaffold(
              body: SizedBox(
                width: 400,
                height: 220,
                child: NoteStaff(
                  currentNote: const MusicalNote(base: BaseNote.a, octave: 4),
                  temperamentSize: 12,
                  keySignature: 2,
                  onKeySignatureChanged: (_) {},
                  onStaffClefChanged: (_) {},
                ),
              ),
            ),
          ),
        );

        expect(find.byIcon(Icons.music_note), findsNothing);
        expect(find.text('♯'), findsOneWidget);
        expect(find.text('♭'), findsOneWidget);

        // Switching to 31-EDO hides key signature buttons
        await tester.pumpWidget(
          MaterialApp(
            theme: TunerTheme.light(),
            home: Scaffold(
              body: SizedBox(
                width: 400,
                height: 220,
                child: NoteStaff(
                  currentNote: const MusicalNote(base: BaseNote.a, octave: 4),
                  temperamentSize: 31,
                  keySignature: 2,
                  onKeySignatureChanged: (_) {},
                  onStaffClefChanged: (_) {},
                ),
              ),
            ),
          ),
        );

        expect(find.text('♯'), findsNothing);
        expect(find.text('♭'), findsNothing);
        expect(find.byIcon(Icons.music_note), findsNothing);
      },
    );

    test(
      'STAFF-P1-4: AppPreferences and TunerController persist and restore staffClef and keySignature',
      () async {
        final prefs = AppPreferences();
        prefs.setStaffClef(StaffClef.bass);
        prefs.setKeySignature(-4);
        await prefs.save();

        final reloaded = AppPreferences();
        await reloaded.load();
        expect(reloaded.staffClef, StaffClef.bass);
        expect(reloaded.keySignature, -4);

        final container = ProviderContainer();
        addTearDown(container.dispose);
        final notifier = container.read(tunerControllerProvider.notifier);
        notifier.initializeWithPreferences(reloaded, startAudio: false);

        notifier.setStaffClef(StaffClef.tenor);
        notifier.setKeySignature(5);

        final prefsAfter = container.read(tunerControllerProvider).preferences;
        expect(prefsAfter.staffClef, StaffClef.tenor);
        expect(prefsAfter.keySignature, 5);
      },
    );

    testWidgets(
      'STAFF-P1-1: InstrumentTunerScreen shows NoteStaff in chromatic mode iff chromaticAsStaff is true',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(600, 900));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(
          MaterialApp(
            theme: TunerTheme.light(),
            home: const InstrumentTunerScreen(
              initialInstrument: PredefinedInstruments.chromatic,
              chromaticAsStaff: true,
              currentFrequency: 440.0,
              frameSeq: 1,
            ),
          ),
        );
        expect(find.byType(NoteStaff), findsOneWidget);

        // Disable chromaticAsStaff -> NoteStaff disappears
        await tester.pumpWidget(
          MaterialApp(
            theme: TunerTheme.light(),
            home: const InstrumentTunerScreen(
              initialInstrument: PredefinedInstruments.chromatic,
              chromaticAsStaff: false,
              currentFrequency: 440.0,
              frameSeq: 2,
            ),
          ),
        );
        expect(find.byType(NoteStaff), findsNothing);

        // Non-chromatic instrument with chromaticAsStaff=true -> still hides NoteStaff
        await tester.pumpWidget(
          MaterialApp(
            theme: TunerTheme.light(),
            home: const InstrumentTunerScreen(
              initialInstrument: PredefinedInstruments.guitarStandard,
              chromaticAsStaff: true,
              currentFrequency: 440.0,
              frameSeq: 3,
            ),
          ),
        );
        expect(find.byType(NoteStaff), findsNothing);
      },
    );
  });
}
