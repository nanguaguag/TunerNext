import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/core/theme/tuner_theme.dart';
import 'package:tuner_flutter/domain/models/musical_note.dart';
import 'package:tuner_flutter/domain/temperaments/equal_temperament.dart';
import 'package:tuner_flutter/domain/tuning/frequency_to_note_converter.dart';
import 'package:tuner_flutter/ui/dialogs/reference_note_dialog.dart';

void main() {
  group('ReferenceNoteDialog Widget', () {
    testWidgets('19-EDO offers actual scale degrees as reference notes', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1000, 1500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      final temperament = EqualTemperament.edo(19);
      MusicalNote? selected;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ReferenceNoteDialog(
              initialNote: const MusicalNote(base: BaseNote.a, octave: 4),
              initialFrequency: 440,
              temperament: temperament,
              onConfirm: (note, _) => selected = note,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ChoiceChip), findsNWidgets(19));
      await tester.tap(find.byType(ChoiceChip).last);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(selected, isNotNull);
      expect(
        FrequencyToNoteConverter(
          temperament: temperament,
        ).getNoteIndex(selected!),
        isNotNull,
      );
    });

    testWidgets('renders initial note, frequency and presets', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: TunerTheme.light(),
          home: Scaffold(
            body: ReferenceNoteDialog(
              initialNote: const MusicalNote(base: BaseNote.a, octave: 4),
              initialFrequency: 440.0,
              onConfirm: (note, freq) {},
            ),
          ),
        ),
      );

      expect(find.text('Reference Pitch'), findsOneWidget);
      expect(find.text('440.0'), findsOneWidget);
      expect(find.text('440 Hz (Concert)'), findsOneWidget);
      expect(find.text('432 Hz (Verdi)'), findsOneWidget);
    });

    testWidgets('preset tap updates frequency field', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: TunerTheme.light(),
          home: Scaffold(
            body: ReferenceNoteDialog(
              initialNote: const MusicalNote(base: BaseNote.a, octave: 4),
              initialFrequency: 440.0,
              onConfirm: (note, freq) {},
            ),
          ),
        ),
      );

      // Tap 432 Hz preset
      await tester.tap(find.text('432 Hz (Verdi)'));
      await tester.pumpAndSettle();

      expect(find.text('432.0'), findsOneWidget);
    });

    testWidgets('validation prevents invalid or negative frequencies', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: TunerTheme.light(),
          home: Scaffold(
            body: ReferenceNoteDialog(
              initialNote: const MusicalNote(base: BaseNote.a, octave: 4),
              initialFrequency: 440.0,
              onConfirm: (note, freq) {},
            ),
          ),
        ),
      );

      // Enter negative frequency
      await tester.enterText(find.byType(TextField), '-100');
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      expect(find.text('Frequency must be greater than zero'), findsOneWidget);
    });
  });
}
