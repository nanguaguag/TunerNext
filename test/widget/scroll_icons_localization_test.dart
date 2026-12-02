import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/l10n/app_localizations.dart';
import 'package:tuner_flutter/ui/instruments/scroll_icons.dart';

void main() {
  testWidgets('string navigation semantics use the selected locale', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: Row(children: [ScrollCenterIcon(), ScrollNextIcon()]),
        ),
      ),
    );
    final semantics = tester.ensureSemantics();
    expect(find.bySemanticsLabel('将琴弦列表移至中央'), findsOneWidget);
    expect(find.bySemanticsLabel('移至下一个匹配的琴弦'), findsOneWidget);
    semantics.dispose();
  });
}
