import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tuner_flutter/data/preferences/app_preferences.dart';
import 'package:tuner_flutter/main.dart';
import 'package:tuner_flutter/ui/common/quick_settings_bar.dart';
import 'package:tuner_flutter/ui/dialogs/reference_note_dialog.dart';
import 'package:tuner_flutter/ui/common/notation_icons.dart';
import 'package:tuner_flutter/ui/instruments/instruments_screen.dart';
import 'package:tuner_flutter/ui/screens/preferences_screen.dart';
import 'package:tuner_flutter/ui/screens/scientific_tuner_screen.dart';
import 'package:tuner_flutter/ui/screens/stretch_tuning_overview_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('TunerApp boots into InstrumentTunerScreen by default', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final prefs = AppPreferences();

    await tester.pumpWidget(
      ProviderScope(child: TunerApp(initialPreferences: prefs)),
    );
    await tester.pumpAndSettle();

    // Verify Instrument Tuner Screen is loaded
    expect(find.text('6-string guitar'), findsOneWidget);
    expect(find.text('Tuner'), findsOneWidget);
    expect(
      find.byIcon(Icons.analytics_outlined),
      findsOneWidget,
    ); // Switch to scientific mode button
  });

  testWidgets('mobile reference pitch uses the same page from both entrances', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(
      ProviderScope(child: TunerApp(initialPreferences: AppPreferences())),
    );
    await tester.pumpAndSettle();

    Future<void> openQuickReference() async {
      await tester.tap(
        find.descendant(
          of: find.byType(QuickSettingsBar),
          matching: find.text('440.0 Hz'),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<ReferenceNoteDialog>(find.byType(ReferenceNoteDialog))
            .asPage,
        isTrue,
      );
      expect(find.byType(AlertDialog), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
    }

    await openQuickReference();
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reference frequency').first);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<ReferenceNoteDialog>(find.byType(ReferenceNoteDialog))
          .asPage,
      isTrue,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.analytics_outlined));
    await tester.pumpAndSettle();
    await openQuickReference();
  });

  testWidgets('desktop quick reference pitch remains a dialog', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    tester.view.physicalSize = const Size(1080, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    try {
      await tester.pumpWidget(
        ProviderScope(child: TunerApp(initialPreferences: AppPreferences())),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(QuickSettingsBar),
          matching: find.text('440.0 Hz'),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<ReferenceNoteDialog>(find.byType(ReferenceNoteDialog))
            .asPage,
        isFalse,
      );
      expect(find.byType(AlertDialog), findsOneWidget);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets(
    'TunerApp switches between InstrumentTuner and ScientificTuner via App Bar',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final prefs = AppPreferences();

      await tester.pumpWidget(
        ProviderScope(child: TunerApp(initialPreferences: prefs)),
      );
      await tester.pumpAndSettle();

      // 1. Switch to Scientific Mode
      await tester.tap(find.byIcon(Icons.analytics_outlined));
      await tester.pumpAndSettle();

      expect(find.byType(ScientificTunerScreen), findsOneWidget);
      expect(find.text('Scientific Tuner'), findsOneWidget);

      // 2. Switch back to Instrument Tuner
      await tester.tap(find.byIcon(Icons.tune));
      await tester.pumpAndSettle();

      expect(find.text('6-string guitar'), findsOneWidget);
      expect(find.text('Tuner'), findsOneWidget);
    },
  );

  testWidgets(
    'TunerApp navigates to PreferencesScreen, InstrumentsScreen, and StretchTunings',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final prefs = AppPreferences();

      await tester.pumpWidget(
        ProviderScope(child: TunerApp(initialPreferences: prefs)),
      );
      await tester.pumpAndSettle();

      // 1. Navigate to Settings
      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();

      expect(find.byType(PreferencesScreen), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);

      // Pop back to tuner
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      // 2. Navigate to Instruments
      await tester.tap(find.text('6-string guitar'));
      await tester.pumpAndSettle();

      expect(find.byType(InstrumentsScreen), findsOneWidget);
      expect(find.text('Instruments'), findsOneWidget);

      // Pop back to tuner
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      // 3. Navigate to Stretch Tuning overview
      await tester.tap(find.byType(StretchTuningIconWidget));
      await tester.pumpAndSettle();

      expect(find.byType(StretchTuningOverviewScreen), findsOneWidget);
      expect(find.text('Stretch tuning'), findsOneWidget);
    },
  );
}
