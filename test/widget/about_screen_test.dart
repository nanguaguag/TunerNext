import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/core/theme/tuner_theme.dart';
import 'package:tuner_flutter/l10n/app_localizations.dart';
import 'package:tuner_flutter/ui/screens/about_screen.dart';

void main() {
  group('AboutScreen Widget Tests', () {
    testWidgets('renders app icon, name, version, repository and licenses', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: TunerTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const AboutScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Centered app info
      expect(find.text('Tuner'), findsWidgets);
      expect(find.text('v1.0.1'), findsOneWidget);
      expect(find.byIcon(Icons.tune), findsWidgets);

      // Repository tile
      expect(
        find.text('https://github.com/daniel-freiermuth/Tuner'),
        findsOneWidget,
      );

      // Copy repository URL
      await tester.tap(find.byIcon(Icons.copy_outlined));
      await tester.pumpAndSettle();
      expect(
        find.text('https://github.com/daniel-freiermuth/Tuner'),
        findsWidgets,
      );

      // Tap License Info icon to open dialog
      await tester.tap(find.byIcon(Icons.info_outline));
      await tester.pumpAndSettle();

      expect(find.text('GNU General Public License v3.0'), findsOneWidget);
      expect(find.text('Dismiss'), findsOneWidget);

      // Close dialog
      await tester.tap(find.text('Dismiss'));
      await tester.pumpAndSettle();

      // Third-party licenses entry exists
      expect(find.byIcon(Icons.description_outlined), findsOneWidget);
    });
  });
}
