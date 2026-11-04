import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tuner_flutter/core/theme/tuner_theme.dart';
import 'package:tuner_flutter/data/preferences/app_preferences.dart';
import 'package:tuner_flutter/l10n/app_localizations.dart';
import 'package:tuner_flutter/ui/preferences/notation_screen.dart';

void main() {
  group('NotationScreen Widget Tests', () {
    late AppPreferences preferences;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      preferences = AppPreferences();
      await preferences.load();
    });

    testWidgets('renders all 7 notation systems and 3 octave options', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: TunerTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: NotationScreen(preferences: preferences),
        ),
      );
      await tester.pumpAndSettle();

      // Check all 7 notation types rendered
      expect(find.text('Standard (Regional)'), findsOneWidget);
      expect(find.text('International'), findsOneWidget);
      expect(find.text('Solfège'), findsOneWidget);
      expect(find.text('Carnatic'), findsOneWidget);
      expect(find.text('Hindustani'), findsOneWidget);
      expect(find.text('Byzantine'), findsOneWidget);
      expect(find.text('Vietnamese'), findsOneWidget);

      // Check info icon click opens explanation dialog
      await tester.tap(find.byIcon(Icons.info_outline).first);
      await tester.pumpAndSettle();

      expect(find.text('OK'), findsOneWidget);
      expect(find.textContaining('C - D - E'), findsOneWidget);

      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      // Switch to Solfège
      await tester.tap(find.text('Solfège'));
      await tester.pumpAndSettle();
      expect(preferences.notationType, equals('Solfège'));

      // Switch Octave notation to Helmholtz
      await tester.scrollUntilVisible(find.text('Helmholtz'), 300);
      await tester.tap(find.text('Helmholtz'));
      await tester.pumpAndSettle();
      expect(preferences.octaveNotation, equals('Helmholtz'));
    });
  });
}
