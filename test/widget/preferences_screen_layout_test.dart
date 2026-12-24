import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tuner_flutter/core/theme/tuner_theme.dart';
import 'package:tuner_flutter/data/preferences/app_preferences.dart';
import 'package:tuner_flutter/domain/models/dsp_enums.dart';
import 'package:tuner_flutter/l10n/app_localizations.dart';
import 'package:tuner_flutter/ui/preferences/notation_screen.dart';
import 'package:tuner_flutter/ui/screens/about_screen.dart';
import 'package:tuner_flutter/ui/screens/preferences_screen.dart';

void main() {
  group('PreferencesScreen Layout & Dynamic Sections', () {
    late AppPreferences preferences;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      preferences = AppPreferences();
      await preferences.load();
    });

    testWidgets(
      'renders UI group, conditional DSP parameters, and opens About/Notation screens',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: TunerTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: PreferencesScreen(preferences: preferences),
          ),
        );
        await tester.pumpAndSettle();

        // 1. Scroll down to UI Section items
        await tester.scrollUntilVisible(
          find.text('Theme'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Theme'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('Keep screen on'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Keep screen on'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('Waveform line thickness'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Waveform line thickness'), findsOneWidget);

        // 2. Default algorithm is MPM -> Cutoff Clarity should be visible
        expect(preferences.pitchAlgorithm, equals(PitchAlgorithm.mpm));
        await tester.scrollUntilVisible(
          find.text('Cutoff Clarity'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(find.text('Cutoff Clarity'), findsOneWidget);
        expect(find.text('Max Evaluated Harmonics'), findsNothing);

        // 3. Switch to Classic algorithm -> MPM and TWM parameters hidden
        preferences.setPitchAlgorithm(PitchAlgorithm.classic);
        await tester.pumpAndSettle();
        expect(find.text('Cutoff Clarity'), findsNothing);
        expect(find.text('Max Evaluated Harmonics'), findsNothing);

        // 4. Switch to TWM algorithm -> TWM parameters visible
        preferences.setPitchAlgorithm(PitchAlgorithm.twm);
        await tester.pumpAndSettle();
        expect(find.text('Max Evaluated Harmonics'), findsOneWidget);
        expect(find.text('Cutoff Clarity'), findsNothing);

        // 5. Scroll back up and navigate to NotationScreen
        await tester.scrollUntilVisible(
          find.text('Notation'),
          -300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(find.text('Notation'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Notation'));
        await tester.pumpAndSettle();
        expect(find.byType(NotationScreen), findsOneWidget);

        // Pop back to preferences
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.byType(PreferencesScreen), findsOneWidget);

        // 6. Navigate to AboutScreen
        await tester.scrollUntilVisible(
          find.text('About'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('About'));
        await tester.pumpAndSettle();
        expect(find.byType(AboutScreen), findsOneWidget);
      },
    );
  });
}
