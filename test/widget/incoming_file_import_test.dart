import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tuner_flutter/core/import/incoming_text_file.dart';
import 'package:tuner_flutter/data/preferences/app_preferences.dart';
import 'package:tuner_flutter/domain/instruments/instrument.dart';
import 'package:tuner_flutter/domain/instruments/instrument_io.dart';
import 'package:tuner_flutter/main.dart';
import 'package:tuner_flutter/state/tuner_controller.dart';

class _FakeIncomingFileBridge extends IncomingFileBridge {
  _FakeIncomingFileBridge(this.initial);

  final Object? initial;
  final events = StreamController<Object?>.broadcast();

  @override
  Stream<Object?> get openedFiles => events.stream;

  @override
  Future<Object?> getInitialOpenFile() async => initial;
}

Map<String, Object> _event(String name, String content) => {
  'name': name,
  'bytes': Uint8List.fromList(utf8.encode(content)),
};

void main() {
  testWidgets('Android cold and warm file intents reach persistent user data', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'pref_custom_instruments_data': InstrumentIO.instrumentsListToString([
        const Instrument(name: 'Existing', stableId: 91, isChromatic: true),
      ]),
    });
    final bridge = _FakeIncomingFileBridge(
      _event(
        'cold.ins',
        InstrumentIO.instrumentsListToString([
          const Instrument(name: 'Opened', stableId: 91, isChromatic: true),
        ]),
      ),
    );
    addTearDown(bridge.events.close);
    await tester.pumpWidget(
      ProviderScope(
        child: TunerApp(
          initialPreferences: AppPreferences(),
          incomingFileBridge: bridge,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(TunerHomeScreen)),
    );
    expect(
      container
          .read(tunerControllerProvider)
          .customInstruments
          .map((i) => i.name),
      containsAll(['Existing', 'Opened']),
    );
    final ids = container
        .read(tunerControllerProvider)
        .customInstruments
        .map((i) => i.stableId);
    expect(ids.toSet().length, 2);

    bridge.events.add(
      _event('warm.scl', '! demo.scl\nDemo\n2\n!\n700.0\n2/1\n'),
    );
    await tester.pumpAndSettle();
    expect(
      container.read(tunerControllerProvider).customTemperaments,
      hasLength(1),
    );

    bridge.events.add(
      _event('warm.st', '# version=2.0.0\n\n# Curve\n# Desc\n440.0 2.0\n'),
    );
    await tester.pumpAndSettle();
    expect(
      container.read(tunerControllerProvider).customStretchTunings,
      hasLength(1),
    );
    expect(find.byType(SnackBar), findsWidgets);
  });
}
