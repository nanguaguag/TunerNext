import 'dart:async';
import 'dart:convert';
import 'dart:io';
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
import 'package:tuner_flutter/state/metronome_controller.dart';
import 'package:tuner_flutter/state/tuner_controller.dart';
import 'package:tuner_flutter/ui/metronome/metronome_screen.dart';
import 'package:tuner_flutter/ui/metronome/rhythm_editor.dart';
import 'package:tuner_flutter/ui/metronome/scenes_screen.dart';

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
  final archive = File(
    'test/fixtures/metronome/scenes-6.2.0.txt',
  ).readAsStringSync();
  testWidgets(
    'Opening scenes cold and warm reuses one library and keeps the current practice',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final bridge = _FakeIncomingFileBridge(_event('opening.txt', archive));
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
      final page = find.byType(ScenesScreen);
      final c = tester.widget<ScenesScreen>(page).controller;
      expect(c.scenes.map((s) => s.title), ['摇摆 🎵', 'Test title 2']);
      expect(c.playing, isFalse);
      expect(c.activeScene, isNull);
      expect(c.tempo.bpm, 100);
      await tester.tap(find.byKey(const Key('scene-1')));
      await tester.pumpAndSettle();
      c.setTempo(c.tempo.change(bpm: 131));
      bridge.events.add(_event('', archive));
      bridge.events.add(
        _event('broken.txt', archive.substring(0, archive.length - 12)),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ScenesScreen, skipOffstage: false), findsOneWidget);
      expect(c.scenes.map((s) => s.id), [1, 2, 3, 4]);
      expect(c.activeScene!.id, 1);
      expect(c.playing, isFalse);
      expect(c.tempo.bpm, 131);
      expect(c.sceneModified, isTrue);
      // The library has its own ScaffoldMessenger for undo. After both
      // success messages the error must also be visible on this route.
      for (var i = 0; i < 2; i++) {
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
      }
      expect(find.text('File is invalid: broken.txt'), findsOneWidget);
      await c.flush();
      final restored = MetronomeController();
      addTearDown(restored.dispose);
      await restored.load();
      expect(restored.scenes.map((s) => s.id), [1, 2, 3, 4]);
      expect(restored.activeScene!.id, 1);
      expect(restored.tempo.bpm, 131);
      expect(restored.tempo.beatTicks, 20);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(MetronomeScreen), findsOneWidget);
      await tester.tap(find.byKey(const Key('edit-rhythm')));
      await tester.pumpAndSettle();
      expect(find.byType(RhythmEditor), findsOneWidget);
      bridge.events.add(_event('while-editing.txt', archive));
      await tester.pumpAndSettle();
      expect(c.scenes, hasLength(6));
      expect(find.byType(RhythmEditor), findsOneWidget);
      expect(find.byType(ScenesScreen), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(c.activeScene!.id, 1);
      expect(c.tempo.bpm, 131);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(MetronomeScreen), findsNothing);
    },
  );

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
