import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tuner_flutter/data/preferences/app_preferences.dart';
import 'package:tuner_flutter/domain/models/dsp_enums.dart';
import 'package:tuner_flutter/ui/screens/preferences_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'PreferencesScreen changing appearance triggers notification and updates themeMode',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final prefs = AppPreferences();
      int notificationCount = 0;
      prefs.addListener(() {
        notificationCount++;
      });

      await tester.pumpWidget(
        MaterialApp(home: PreferencesScreen(preferences: prefs)),
      );
      await tester.pumpAndSettle();

      expect(prefs.themeMode, ThemeMode.system);

      // Tap Appearance
      await tester.tap(find.text('Appearance'));
      await tester.pumpAndSettle();

      expect(find.text('Dark'), findsOneWidget);

      // Select Dark mode
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();

      expect(prefs.themeMode, ThemeMode.dark);
      expect(notificationCount, greaterThan(0));
    },
  );

  testWidgets('UI preference edits persist and restore after screen rebuild', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 3600);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final prefs = AppPreferences();
    await tester.pumpWidget(
      MaterialApp(home: PreferencesScreen(preferences: prefs)),
    );
    await tester.pumpAndSettle();

    Future<void> openPreference(String title) async {
      final finder = find.text(title).first;
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await openPreference('Keep Screen On');
    await openPreference('Prefer Flat (♭)');
    await openPreference('Appearance');
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    await openPreference('Pitch Algorithm');
    await tester.tap(find.text('TWM (Two-Way Mismatch)'));
    await tester.pumpAndSettle();
    await openPreference('Acoustic Weighting');
    await tester.tap(find.text('C-Weighting'));
    await tester.pumpAndSettle();
    await openPreference('Notation');
    await tester.tap(find.text('Solfège'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Helmholtz numbered'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    await prefs.save();
    final reloaded = AppPreferences();
    await reloaded.load();
    expect(reloaded.keepScreenOn, isFalse);
    expect(reloaded.preferFlat, isTrue);
    expect(reloaded.themeMode, ThemeMode.dark);
    expect(reloaded.pitchAlgorithm, PitchAlgorithm.twm);
    expect(reloaded.acousticWeighting, AcousticWeightingMode.cWeighting);
    expect(reloaded.notationType, 'Solfège');
    expect(reloaded.octaveNotation, 'Helmholtz Numbered');

    await tester.pumpWidget(
      MaterialApp(home: PreferencesScreen(preferences: reloaded)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Dark'), findsOneWidget);
    expect(find.text('TWM (Two-Way Mismatch)'), findsOneWidget);
    expect(find.text('Solfège, Helmholtz numbered'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
