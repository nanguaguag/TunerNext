import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tuner_flutter/data/preferences/app_preferences.dart';
import 'package:tuner_flutter/domain/models/dsp_enums.dart';
import 'package:tuner_flutter/domain/scala/scala_scale.dart';
import 'package:tuner_flutter/domain/temperaments/custom_temperament.dart';
import 'package:tuner_flutter/ui/preferences/preference_dialogs.dart';
import 'package:tuner_flutter/ui/screens/about_screen.dart';
import 'package:tuner_flutter/ui/screens/preferences_screen.dart';

void main() {
  group('PreferencesScreen Widget Tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    testWidgets('window slider shows the live pYIN search floor at 48 kHz', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 3600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final pref = AppPreferences()
        ..pitchAlgorithm = PitchAlgorithm.pyin
        ..windowSizeExponent = 12;
      await tester.pumpWidget(
        MaterialApp(
          home: PreferencesScreen(preferences: pref, sampleRate: 48000),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Search floor 23.5 Hz @ 48000 Hz'),
        findsOneWidget,
      );

      pref.setWindowSizeExponent(11);
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Search floor 47.0 Hz @ 48000 Hz'),
        findsOneWidget,
      );
    });

    testWidgets('temperament selection forwards the selected stable ID', (
      tester,
    ) async {
      CustomTemperament scale(int id, String description) =>
          CustomTemperament.fromScalaScale(
            ScalaScale(
              name: 'Duplicate',
              description: description,
              intervals: [
                ScalaPitchInterval.fromCents(600),
                ScalaPitchInterval.fromCents(1200),
              ],
            ),
            stableId: id,
          );
      final first = scale(-101, 'First curve');
      final second = scale(-102, 'Second curve');
      int? selectedId;
      await tester.pumpWidget(
        MaterialApp(
          home: PreferencesScreen(
            preferences: AppPreferences(),
            customTemperaments: [first, second],
            selectedTemperament: second,
            onSelectTemperament: (value) => selectedId = value.stableId,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Temperament').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Duplicate').first);
      await tester.pumpAndSettle();
      expect(selectedId, -101);
    });

    testWidgets('renders all preference categories and toggles switches', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 3600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final pref = AppPreferences();
      var changedCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: PreferencesScreen(
            preferences: pref,
            onPreferencesChanged: () => changedCount++,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Check section headers
      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('BASIC'), findsOneWidget);
      expect(find.text('UI & DISPLAY'), findsOneWidget);
      expect(find.text('ADVANCED ACOUSTIC DSP'), findsOneWidget);
      expect(find.text('EXPERT / SCIENTIFIC MODE'), findsOneWidget);
      expect(find.text('OTHERS'), findsOneWidget);

      // Verify Keep Screen On switch
      final keepScreenSwitch = find.widgetWithText(
        SwitchListTile,
        'Keep Screen On',
      );
      expect(keepScreenSwitch, findsOneWidget);
      await tester.tap(keepScreenSwitch);
      await tester.pumpAndSettle();
      expect(pref.keepScreenOn, isFalse);

      // Verify Pitch Algorithm Dialog
      final pitchAlgoItem = find.text('Pitch Algorithm');
      expect(pitchAlgoItem, findsOneWidget);
      await tester.tap(pitchAlgoItem);
      await tester.pumpAndSettle();

      expect(find.byType(PitchAlgorithmDialog), findsOneWidget);
      expect(find.text('TWM (Two-Way Mismatch)'), findsOneWidget);
      await tester.tap(find.text('TWM (Two-Way Mismatch)'));
      await tester.pumpAndSettle();

      expect(pref.pitchAlgorithm, PitchAlgorithm.twm);

      // Verify About Screen
      final aboutItem = find.text('About');
      expect(aboutItem, findsOneWidget);
      await tester.tap(aboutItem);
      await tester.pumpAndSettle();

      expect(find.byType(AboutScreen), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
    });
  });
}
