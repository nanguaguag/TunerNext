import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tuner_flutter/data/preferences/app_preferences.dart';
import 'package:tuner_flutter/domain/instruments/predefined_instruments.dart';
import 'package:tuner_flutter/domain/models/musical_note.dart';
import 'package:tuner_flutter/domain/models/tuning_state.dart';
import 'package:tuner_flutter/domain/tuning/frequency_to_note_converter.dart';
import 'package:tuner_flutter/ui/preferences/preference_dialogs.dart';
import 'package:tuner_flutter/ui/screens/instrument_tuner_screen.dart';
import 'package:tuner_flutter/ui/screens/preferences_screen.dart';
import 'package:tuner_flutter/ui/screens/scientific_tuner_screen.dart';
import 'package:tuner_flutter/ui/tuning/pitch_history.dart';
import 'package:tuner_flutter/ui/tuning/pitch_history_state.dart';

void main() {
  group('PitchHistory UX, silence freeze, and Theme/UI Display split', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test(
      'AppPreferences persists and resets spacing and exponential scale',
      () async {
        final prefs = AppPreferences();
        expect(prefs.pitchHistoryNoteSpacing, 0.6);
        expect(prefs.pitchHistoryExponentialScale, isFalse);

        prefs.setPitchHistoryNoteSpacing(1.2);
        prefs.setPitchHistoryExponentialScale(true);
        await prefs.save();

        final reloaded = AppPreferences();
        await reloaded.load();
        expect(reloaded.pitchHistoryNoteSpacing, 1.2);
        expect(reloaded.pitchHistoryExponentialScale, isTrue);

        await reloaded.resetToDefaults();
        expect(reloaded.pitchHistoryNoteSpacing, 0.6);
        expect(reloaded.pitchHistoryExponentialScale, isFalse);
      },
    );

    testWidgets(
      'PitchHistory adjusts vertical span with noteSpacing and repaints on exponentialScale',
      (tester) async {
        final state = PitchHistoryState(capacity: 20)..addFrequency(440.0);
        addTearDown(state.dispose);
        final converter = FrequencyToNoteConverter();
        const target = MusicalNote(base: BaseNote.a, octave: 4);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 360,
                height: 240,
                child: PitchHistory(
                  state: state,
                  converter: converter,
                  targetNote: target,
                  targetFrequency: 440.0,
                  tuningState: TuningState.inTune,
                  noteSpacing: 0.6,
                  exponentialScale: false,
                ),
              ),
            ),
          ),
        );

        dynamic painter1 = tester
            .widget<CustomPaint>(
              find.descendant(
                of: find.byType(PitchHistory),
                matching: find.byType(CustomPaint),
              ),
            )
            .painter;
        final spanSmallSpacing =
            (painter1.indexMax as double) - (painter1.indexMin as double);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 360,
                height: 240,
                child: PitchHistory(
                  state: state,
                  converter: converter,
                  targetNote: target,
                  targetFrequency: 440.0,
                  tuningState: TuningState.inTune,
                  noteSpacing: 1.5,
                  exponentialScale: true,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        dynamic painter2 = tester
            .widget<CustomPaint>(
              find.descendant(
                of: find.byType(PitchHistory),
                matching: find.byType(CustomPaint),
              ),
            )
            .painter;
        final spanLargeSpacing =
            (painter2.indexMax as double) - (painter2.indexMin as double);

        expect(spanSmallSpacing, greaterThan(spanLargeSpacing));
        expect(painter2.exponentialScale, isTrue);
        expect(painter2.shouldRepaint(painter1), isTrue);
      },
    );

    testWidgets(
      'InstrumentTunerScreen freezes pitch curve and turns point gray on silence',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: InstrumentTunerScreen(
              initialInstrument: PredefinedInstruments.chromatic,
              currentFrequency: 440.0,
              frameSeq: 1,
            ),
          ),
        );
        await tester.pump();

        await tester.pumpWidget(
          MaterialApp(
            home: InstrumentTunerScreen(
              initialInstrument: PredefinedInstruments.chromatic,
              currentFrequency: 442.0,
              frameSeq: 2,
            ),
          ),
        );
        await tester.pump();

        var ph = tester.widget<PitchHistory>(find.byType(PitchHistory));
        expect(ph.state.size, 2);
        expect(ph.state.latestFrequency, 442.0);
        expect(ph.tuningState, isNot(TuningState.unknown));

        // Feed silence (null)
        await tester.pumpWidget(
          MaterialApp(
            home: InstrumentTunerScreen(
              initialInstrument: PredefinedInstruments.chromatic,
              currentFrequency: null,
              frameSeq: 3,
            ),
          ),
        );
        await tester.pump();

        ph = tester.widget<PitchHistory>(find.byType(PitchHistory));
        expect(ph.state.size, 2);
        expect(ph.state.latestFrequency, 442.0);
        expect(ph.tuningState, TuningState.unknown);
      },
    );

    testWidgets('ScientificTunerScreen freezes pitch curve on silence', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ScientificTunerScreen(
            targetNote: MusicalNote(base: BaseNote.a, octave: 4),
            targetFrequency: 440.0,
            currentFrequency: 440.0,
            tuningState: TuningState.inTune,
            frameSeq: 1,
          ),
        ),
      );
      await tester.pump();

      var ph = tester.widget<PitchHistory>(find.byType(PitchHistory));
      expect(ph.state.size, 1);
      expect(ph.state.latestFrequency, 440.0);

      await tester.pumpWidget(
        const MaterialApp(
          home: ScientificTunerScreen(
            targetNote: MusicalNote(base: BaseNote.a, octave: 4),
            targetFrequency: 440.0,
            currentFrequency: null,
            tuningState: TuningState.unknown,
            frameSeq: 2,
          ),
        ),
      );
      await tester.pump();

      ph = tester.widget<PitchHistory>(find.byType(PitchHistory));
      expect(ph.state.size, 1);
      expect(ph.state.latestFrequency, 440.0);
      expect(ph.tuningState, TuningState.unknown);
    });

    testWidgets(
      'PreferencesScreen splits Theme from UI & Display settings and exposes spacing controls',
      (tester) async {
        tester.view.physicalSize = const Size(800, 3600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final prefs = AppPreferences();
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(platform: TargetPlatform.android),
            home: PreferencesScreen(preferences: prefs),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Theme'), findsOneWidget);
        expect(find.text('Appearance'), findsNothing);
        expect(find.text('Show bottom bar'), findsOneWidget);
        expect(find.text('Scientific Tuner sections'), findsOneWidget);
        expect(find.text('Pitch graph spacing'), findsOneWidget);
        expect(find.text('True pitch scale (exponential)'), findsOneWidget);

        // Theme dialog only has color/theme settings
        await tester.tap(find.text('Theme'));
        await tester.pumpAndSettle();
        expect(find.byType(AppearanceDialog), findsOneWidget);
        expect(find.text('Black background in dark mode'), findsOneWidget);
        expect(find.text('Color accents from system'), findsOneWidget);
        expect(find.text('Show bottom bar'), findsNothing);
        expect(find.text('Scientific Tuner sections'), findsNothing);
        await tester.pageBack();
        await tester.pumpAndSettle();

        // Scientific Tuner sections opens ScientificSectionsDialog
        await tester.tap(find.text('Scientific Tuner sections'));
        await tester.pumpAndSettle();
        expect(find.byType(ScientificSectionsDialog), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();

        // Toggle exponential scale in UI & Display
        await tester.tap(find.text('True pitch scale (exponential)'));
        await tester.pumpAndSettle();
        expect(prefs.pitchHistoryExponentialScale, isTrue);
      },
    );
  });
}
