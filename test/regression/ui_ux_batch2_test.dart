import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tuner_flutter/audio/audio_source_interface.dart';
import 'package:tuner_flutter/data/preferences/app_preferences.dart';
import 'package:tuner_flutter/domain/instruments/predefined_instruments.dart';
import 'package:tuner_flutter/domain/models/musical_note.dart';
import 'package:tuner_flutter/domain/models/tuning_state.dart';
import 'package:tuner_flutter/ui/common/audio_error_banner.dart';
import 'package:tuner_flutter/ui/common/quick_settings_bar.dart';
import 'package:tuner_flutter/ui/plot/autocorrelation_plot.dart';
import 'package:tuner_flutter/ui/plot/spectrum_plot.dart';
import 'package:tuner_flutter/ui/preferences/preference_dialogs.dart';
import 'package:tuner_flutter/ui/screens/instrument_tuner_screen.dart';
import 'package:tuner_flutter/ui/screens/preferences_screen.dart';
import 'package:tuner_flutter/ui/screens/scientific_tuner_screen.dart';
import 'package:tuner_flutter/ui/staff/note_staff.dart';
import 'package:tuner_flutter/ui/tuning/pitch_history.dart';
import 'package:tuner_flutter/ui/tuning/pitch_history_state.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('UI/UX Batch 2', () {
    test(
      'AppPreferences persists and resets bottom bar and scientific sections',
      () async {
        final prefs = AppPreferences();
        expect(prefs.showQuickSettingsBar, isTrue);
        expect(prefs.scientificSectionOrder, ScientificSection.values);
        expect(
          prefs.enabledScientificSections,
          ScientificSection.values.toSet(),
        );

        prefs.setShowQuickSettingsBar(false);
        prefs.setScientificSectionEnabled(ScientificSection.spectrum, false);
        prefs.setScientificSectionOrder(const [
          ScientificSection.noteStaff,
          ScientificSection.pitchHistory,
          ScientificSection.autocorrelation,
          ScientificSection.spectrum,
        ]);
        await prefs.save();

        final reloaded = AppPreferences();
        await reloaded.load();
        expect(reloaded.showQuickSettingsBar, isFalse);
        expect(
          reloaded.enabledScientificSections.contains(
            ScientificSection.spectrum,
          ),
          isFalse,
        );
        expect(
          reloaded.scientificSectionOrder.first,
          ScientificSection.noteStaff,
        );

        await reloaded.resetToDefaults();
        expect(reloaded.showQuickSettingsBar, isTrue);
        expect(reloaded.scientificSectionOrder, ScientificSection.values);
        expect(
          reloaded.enabledScientificSections,
          ScientificSection.values.toSet(),
        );
      },
    );

    testWidgets(
      'InstrumentTunerScreen and ScientificTunerScreen respect showQuickSettingsBar and sectionOrder/enabledSections',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          MaterialApp(
            home: InstrumentTunerScreen(
              initialInstrument: PredefinedInstruments.chromatic,
              showQuickSettingsBar: false,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(QuickSettingsBar), findsNothing);

        await tester.pumpWidget(
          MaterialApp(
            home: ScientificTunerScreen(
              targetNote: const MusicalNote(base: BaseNote.a, octave: 4),
              targetFrequency: 440.0,
              referenceFrequency: 440.0,
              referenceNote: const MusicalNote(base: BaseNote.a, octave: 4),
              temperamentName: 'EDO 12',
              showQuickSettingsBar: false,
              sectionOrder: const [
                ScientificSection.noteStaff,
                ScientificSection.pitchHistory,
                ScientificSection.autocorrelation,
                ScientificSection.spectrum,
              ],
              enabledSections: const {
                ScientificSection.noteStaff,
                ScientificSection.pitchHistory,
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(QuickSettingsBar), findsNothing);
        expect(find.byType(SpectrumPlot), findsNothing);
        expect(find.byType(AutocorrelationPlot), findsNothing);
        expect(find.byType(PitchHistory), findsOneWidget);
        expect(find.byType(NoteStaff), findsOneWidget);

        // Order check: NoteStaff appears above PitchHistory in portrait Column
        final staffTop = tester.getTopLeft(find.byType(NoteStaff)).dy;
        final historyTop = tester.getTopLeft(find.byType(PitchHistory)).dy;
        expect(staffTop, lessThan(historyTop));
      },
    );

    testWidgets(
      'PreferencesScreen opens sub-settings as full page on mobile and Dialog on desktop',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final prefs = AppPreferences();

        // Mobile: TargetPlatform.android -> Navigator.push full page (no AlertDialog)
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(platform: TargetPlatform.android),
            home: PreferencesScreen(preferences: prefs),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Theme'));
        await tester.pumpAndSettle();
        expect(find.byType(AppearanceDialog), findsOneWidget);
        expect(find.byType(AlertDialog), findsNothing);
        expect(find.text('Show bottom bar'), findsNothing);
        await tester.pageBack();
        await tester.pumpAndSettle();

        await tester.tap(find.text('Show bottom bar'));
        await tester.pumpAndSettle();
        expect(prefs.showQuickSettingsBar, isFalse);

        // Desktop: TargetPlatform.macOS -> showDialog popup (AlertDialog)
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(platform: TargetPlatform.macOS),
            home: PreferencesScreen(preferences: prefs),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Theme'));
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsOneWidget);
        await tester.tap(find.text('Done'));
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'ScientificTunerScreen shows AudioErrorActionButton in AppBar and opens Retry dialog',
      (tester) async {
        var retried = false;
        await tester.pumpWidget(
          MaterialApp(
            home: ScientificTunerScreen(
              targetNote: const MusicalNote(base: BaseNote.a, octave: 4),
              targetFrequency: 440.0,
              referenceFrequency: 440.0,
              referenceNote: const MusicalNote(base: BaseNote.a, octave: 4),
              temperamentName: 'EDO 12',
              audioError: const MicrophoneUnavailableError('No mic'),
              onRetryAudio: () => retried = true,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AudioErrorBanner), findsNothing);
        expect(find.byType(AudioErrorActionButton), findsOneWidget);

        await tester.tap(find.byType(AudioErrorActionButton));
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsOneWidget);
        expect(find.text('Retry'), findsOneWidget);

        await tester.tap(find.text('Retry'));
        await tester.pumpAndSettle();
        expect(retried, isTrue);
      },
    );

    testWidgets(
      'PitchHistory honors lineWidth even when tuningState is TuningState.unknown',
      (tester) async {
        final historyState = PitchHistoryState(capacity: 10);
        historyState.addFrequency(440.0);
        historyState.addFrequency(441.0);
        historyState.addFrequency(null);

        final widget = PitchHistory(
          state: historyState,
          targetNote: const MusicalNote(base: BaseNote.a, octave: 4),
          lineWidth: 4.5,
        );
        expect(widget.lineWidthInactive, isNull);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 300,
                height: 200,
                child: PitchHistory(
                  state: historyState,
                  targetNote: const MusicalNote(base: BaseNote.a, octave: 4),
                  targetFrequency: 440.0,
                  tuningState: TuningState.unknown,
                  lineWidth: 4.5,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(PitchHistory), findsOneWidget);
      },
    );
  });
}
