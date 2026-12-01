import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/domain/instruments/instrument.dart';
import 'package:tuner_flutter/domain/instruments/predefined_instruments.dart';
import 'package:tuner_flutter/ui/instruments/instruments_screen.dart';

void main() {
  testWidgets(
    'long press selects multiple instruments for share and undoable delete',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      const first = Instrument(
        name: 'First custom',
        stableId: 301,
        isChromatic: true,
      );
      const second = Instrument(
        name: 'Second custom',
        stableId: 302,
        isChromatic: true,
      );
      final changes = <List<Instrument>>[];
      List<Instrument>? shared;
      var selectedAfterUndo = false;
      await tester.pumpWidget(
        MaterialApp(
          home: InstrumentsScreen(
            selectedInstrument: first,
            customInstruments: const [first, second],
            onSelectInstrument: (item) => selectedAfterUndo = item == first,
            onCustomInstrumentsChanged: (items) =>
                changes.add(List<Instrument>.from(items)),
            onShareSelectedInstruments: (items) async => shared = items,
          ),
        ),
      );
      await tester.longPress(find.widgetWithText(ListTile, 'First custom'));
      await tester.tap(find.widgetWithText(ListTile, 'Second custom'));
      await tester.pump();
      expect(find.text('2'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey('share_selected_instruments')),
      );
      await tester.pump();
      expect(shared?.map((item) => item.name), [
        'First custom',
        'Second custom',
      ]);
      await tester.tap(
        find.byKey(const ValueKey('delete_selected_instruments')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('First custom'), findsNothing);
      expect(find.text('Second custom'), findsNothing);
      expect(changes.single, isEmpty);
      await tester.tap(find.text('Undo'));
      await tester.pump();
      expect(find.text('First custom'), findsOneWidget);
      expect(find.text('Second custom'), findsOneWidget);
      expect(changes.last, [first, second]);
      expect(selectedAfterUndo, isTrue);
    },
  );

  testWidgets('predefined selection can be shared but cannot be deleted', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: InstrumentsScreen(
          selectedInstrument: PredefinedInstruments.guitarStandard,
          onSelectInstrument: (_) {},
          onShareSelectedInstruments: (_) async {},
        ),
      ),
    );
    await tester.longPress(find.widgetWithText(ListTile, '6-string guitar'));
    await tester.pump();
    expect(
      find.byKey(const ValueKey('share_selected_instruments')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('delete_selected_instruments')),
      findsNothing,
    );
  });
}
