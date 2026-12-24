import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' show CheckedState;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tuner_flutter/audio/metronome_mixer.dart';
import 'package:tuner_flutter/audio/metronome_player.dart';
import 'package:tuner_flutter/data/scene_files.dart';
import 'package:tuner_flutter/domain/metronome/rhythm.dart';
import 'package:tuner_flutter/domain/metronome/scene_io.dart';
import 'package:tuner_flutter/ui/metronome/scenes_screen.dart';
import 'package:tuner_flutter/l10n/app_localizations.dart';
import 'package:tuner_flutter/state/metronome_controller.dart';
import 'package:tuner_flutter/ui/metronome/metronome_screen.dart';
import 'package:tuner_flutter/ui/metronome/note_staff.dart';

class _Files extends SceneFiles {
  SceneFile? next;
  Uri? uri = Uri.parse('content://test/selected.txt');
  String? written;
  bool fail = false;
  @override
  Future<SceneFile?> pick() async => next;
  @override
  Future<Uri?> write(String contents) async {
    if (fail) throw StateError('Storage unavailable');
    written = contents;
    return uri;
  }
}

class _Output implements MetronomeOutput {
  @override
  void setBank(Map<Drum, Float32List> samples) {}

  final starts = <Score>[];
  final reports = <void Function(Playhead)>[];
  Completer<void>? done;
  double gain = 1;

  @override
  void prepare() {}
  @override
  Future<void> play(
    Score score,
    void Function(Playhead) report, {
    bool once = false,
    Float32List? preview,
  }) {
    expect(done, isNull);
    starts.add(score);
    reports.add(report);
    done = Completer<void>();
    report(
      Playhead(
        column: 0,
        beat: 0,
        fraction: 0,
        bpm: score.tempo.bpm,
        tempoRevision: score.tempoRevision,
      ),
    );
    return done!.future;
  }

  @override
  Future<void> stop() async {
    done?.complete();
    done = null;
  }

  @override
  void update(Score score) {}
  @override
  void setVolume(double scaling) => gain = scaling;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late MetronomeController c;
  late _Output audio;
  void init() {
    SharedPreferences.setMockInitialValues({});
    audio = _Output();
    c = MetronomeController(output: audio);
    addTearDown(c.dispose);
  }

  Finder key(String name) => find.byKey(Key(name));
  Future<void> show(WidgetTester t, {Size size = const Size(390, 844)}) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MetronomeScreen(controller: c),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.pumpAndSettle();
    await t.tap(f);
    await t.pumpAndSettle();
  }

  Future<void> menu(WidgetTester t, String id, String label) async {
    await tap(t, key(id));
    await tap(t, find.text(label));
  }

  test(
    'A reordered Kotlin widget list retains the separate mixer order on load, playback and re-export',
    () async {
      init();
      c.addSpeed(delta: 10, every: 1, limit: 120, stopAtLimit: false);
      c.addSpeed(delta: -5, every: 1, limit: 90, stopAtLimit: false);
      c.saveScene('Two ramps', c.snapshot());
      final text = SceneIO.serialize(c.scenes);
      final data = jsonDecode(text.substring(50));
      final widgets = data[0]['widgets']['widgets'] as List;
      widgets.insert(4, widgets.removeAt(5));
      c.appendScenes(
        SceneIO.deserialize(text.substring(0, 51) + jsonEncode(data)),
      );
      c.selectScene(2);
      expect(c.sceneModified, isFalse);
      expect(c.panels.whereType<SpeedPanel>().map((p) => p.id), [2, 1]);
      expect(c.speeds.map((s) => s.delta), [10, -5]);
      c.togglePlay();
      expect(audio.starts.single.speeds.map((s) => s.delta), [10, -5]);
      await c.stop();
      c.overwriteScene();
      await c.flush();
      final restored = MetronomeController(output: audio);
      addTearDown(restored.dispose);
      await restored.load();
      expect(restored.sceneModified, isFalse);
      expect(restored.panels.whereType<SpeedPanel>().map((p) => p.id), [2, 1]);
      expect(restored.speeds.map((s) => s.id), [1, 2]);
      final exported = SceneIO.serialize(restored.scenes.skip(1));
      // Export assigns new, unique widget keys in visual order. Effect
      // references must still point at the original position in the mixer.
      for (final (index, widget) in widgets.indexed) {
        widget['key'] = index;
      }
      expect(jsonDecode(exported.substring(50)), data);
    },
  );

  testWidgets(
    'Save, overwrite, save as, detach and load retain independent snapshots',
    (t) async {
      init();
      await show(t);
      await tap(t, key('scene-library'));
      expect(find.text('Currently no saved scenes.'), findsOneWidget);
      await tap(t, key('scenes-back'));
      await tap(t, key('scene-save'));
      expect(t.testTextInput.isVisible, isTrue);
      await t.enterText(key('scene-name'), 'discard');
      await tap(t, key('scene-name-clear'));
      expect(t.widget<TextField>(key('scene-name')).controller!.text, isEmpty);
      await tap(t, find.text('Cancel'));
      expect(c.scenes, isEmpty);
      await tap(t, key('scene-save'));
      await t.enterText(key('scene-name'), 'A');
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pumpAndSettle();
      expect(c.activeScene!.title, 'A');
      await tap(t, key('speed-1'));
      expect(
        t.widget<Text>(find.text('A *')).style!.fontStyle,
        FontStyle.italic,
      );
      await menu(t, 'scene-menu', 'Save');
      expect(c.scenes.single.snapshot.bpm, 101);
      expect(c.sceneModified, isFalse);
      await tap(t, key('speed-1'));
      await menu(t, 'scene-menu', 'Save as …');
      expect(t.widget<TextField>(key('scene-name')).controller!.text, 'A');
      await t.enterText(key('scene-name'), 'B');
      await tap(t, key('scene-name-save'));
      expect(c.scenes.map((e) => e.snapshot.bpm), [101, 102]);
      await menu(t, 'scene-menu', 'New');
      expect(c.activeScene, isNull);
      expect(c.tempo.bpm, 102);
      await tap(t, key('scene-library'));
      expect(key('scene-active'), findsNothing);
      await tap(t, key('scene-1'));
      expect(c.tempo.bpm, 101);
      expect(t.widget<Text>(key('scene-active')).data, 'A');
      await tap(t, key('scenes-back'));
      await menu(t, 'scene-menu', 'Move down');
      expect(c.displayPanels[1], ScenePanel.library);
      expect(c.sceneModified, isFalse);
      await c.flush();
      final restored = MetronomeController();
      addTearDown(restored.dispose);
      await restored.load();
      expect(restored.scenes.length, 2);
      expect(restored.activeScene!.title, 'A');
      expect(restored.displayPanels[1], ScenePanel.library);
      restored.selectScene(2);
      expect(restored.displayPanels.first, ScenePanel.library);
      expect(restored.tempo.bpm, 102);
      await restored.flush();
    },
  );

  testWidgets(
    'Switching live restarts from the selected rhythm, discards stale reports and respects endpoints',
    (t) async {
      init();
      c.saveScene('Solo', c.snapshot());
      c.setTempo(c.tempo.change(bpm: 130, beat: NoteValue.eighth));
      c.finishEdit(
        Rhythm([
          [const RhythmNote(sound: Drum.claves), const RhythmNote()],
          [const RhythmNote()],
        ]),
      );
      c.addVolume();
      c.editVolume(c.panels.last as VolumePanel, volume: .25);
      c.addStop(cycles: 3);
      c.saveScene('Duo', c.snapshot());
      await show(t, size: const Size(320, 568));
      await tap(t, key('scene-library'));
      expect(find.byType(NoteStaff), findsNWidgets(3));
      expect(t.widget<IconButton>(key('scene-next')).onPressed, isNull);
      await tap(t, key('scene-play'));
      expect(audio.starts.single.tempo.beat, NoteValue.eighth);
      expect(audio.gain, .25);
      expect(key('scene-position'), findsOneWidget);
      expect(key('scene-ticks'), findsOneWidget);
      await tap(t, key('scene-previous'));
      expect(audio.starts.length, 2);
      expect(audio.gain, 1);
      expect(c.tempo.bpm, 100);
      expect(c.rhythm.lines.length, 1);
      expect(c.stops, isEmpty);
      expect(t.widget<IconButton>(key('scene-previous')).onPressed, isNull);
      audio.reports.first(
        const Playhead(column: 1, beat: 2, fraction: 0, bpm: 350),
      );
      expect(c.position.value!.column, 0);
      await tap(t, key('scene-next'));
      expect(audio.starts.last.stops.single.cycles, 3);
      expect(c.playing, isTrue);
      await tap(t, key('scene-2'));
      expect(audio.starts.length, 4);
      await menu(t, 'scene-controls-menu', 'Tick visualization');
      await tap(t, find.text('Off'));
      expect(key('scene-ticks'), findsNothing);
      expect(c.style, TickStyle.alternate);
      await menu(t, 'scene-controls-menu', 'Tick visualization');
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(Divider),
        ),
        findsOneWidget,
      );
      await tap(t, find.text('Follow main theme'));
      expect(key('scene-ticks'), findsOneWidget);
      await menu(t, 'scenes-menu', 'Compact view');
      expect(find.byType(NoteStaff), findsNothing);
      expect(find.text('130 bpm'), findsOneWidget);
      await tap(t, key('scene-play'));
      expect(c.playing, isFalse);
      await tap(t, key('scene-1'));
      expect(audio.starts.length, 4);
      expect(c.tempo.bpm, 100);
      await menu(t, 'scenes-menu', 'Detailed view');
      expect(find.byType(NoteStaff), findsNWidgets(3));
      await c.flush();
    },
  );

  test(
    'Scene snapshots own effect settings and layout but respect current global limits',
    () async {
      init();
      c.addMute(percent: 35, startCycle: 4);
      c.addVolume();
      c.addSpeed(delta: -5, every: 3, limit: 70, stopAtLimit: true);
      c.addStop(cycles: 8);
      c.addTapIn();
      c.editTapIn(c.panels.last as TapInPanel, autoStart: true, taps: 5);
      c.addStopwatch();
      c.editStopwatch(
        c.panels.last as StopwatchPanel,
        countBars: true,
        periodMillis: 300,
      );
      c.toggleCollapsed(c.panels.last);
      c.move(c.panels.last, -1);
      c.setStyle(TickStyle.blink);
      c.setSceneStyle(TickStyle.bounce);
      c.setSensitivity(9);
      c.toggleSceneView();
      c.saveScene('All', c.snapshot());
      final frozen = jsonEncode(c.activeScene);
      c.editMute(c.panels.whereType<MutePanel>().single, percent: 100);
      c.deleteEffect(c.panels.last as EffectPanel);
      c.setTempo(c.tempo.change(min: 110, step: 5));
      expect(c.sceneModified, isTrue);
      expect(jsonEncode(c.activeScene), frozen);
      await c.flush();
      final restored = MetronomeController();
      addTearDown(restored.dispose);
      await restored.load();
      expect(restored.failure, isNull);
      expect(restored.sceneModified, isTrue);
      expect(restored.sceneStyle, TickStyle.bounce);
      expect(restored.compactScenes, isTrue);
      restored.selectScene(1);
      expect(restored.tempo.bpm, 110);
      expect(restored.tempo.step, 5);
      expect(restored.mutes.single.percent, 35);
      expect(restored.panels.whereType<TapInPanel>().single.effect.taps, 5);
      expect(restored.collapsed.single.storageKey, 'stopwatch-6');
      expect(restored.sensitivity, 9);
      expect(restored.style, TickStyle.blink);
      expect(jsonEncode(restored.activeScene), frozen);
      restored.addVolume();
      expect(restored.panels.last.storageKey, 'volume-7');
      await restored.flush();
    },
  );

  void seed(int count) {
    for (var i = 1; i <= count; i++) {
      c.setTempo(c.tempo.change(bpm: 100.0 + i));
      c.saveScene('Part $i', c.snapshot());
    }
  }

  testWidgets('Scene rows distinguish the active tempo from batch selection', (
    t,
  ) async {
    init();
    seed(2);
    await show(t);
    await tap(t, key('scene-library'));
    final first = key('scene-1');
    final second = key('scene-2');
    final active = t.getSemantics(second).getSemanticsData();
    expect(active.flagsCollection.isSelected.toBoolOrNull(), isTrue);
    expect(active.label, contains('Quarter, 102 bpm'));
    expect(active.label, isNot(contains('=')));
    await t.longPress(first);
    await t.pumpAndSettle();
    final selected = t.getSemantics(first).getSemanticsData();
    expect(selected.flagsCollection.isSelected.toBoolOrNull(), isFalse);
    expect(selected.flagsCollection.isChecked, CheckedState.isTrue);
    expect(
      t.getSemantics(second).getSemanticsData().flagsCollection.isChecked,
      CheckedState.isFalse,
    );
    expect(c.activeScene!.title, 'Part 2');
    await tap(t, key('scenes-back'));
    await menu(t, 'scenes-menu', 'Compact view');
    expect(
      t.getSemantics(first).getSemanticsData().label,
      contains('Quarter, 101 bpm'),
    );
    await tap(t, first);
    expect(
      t
          .getSemantics(first)
          .getSemanticsData()
          .flagsCollection
          .isSelected
          .toBoolOrNull(),
      isTrue,
    );
  });

  testWidgets(
    'Scene preview follows the reference staff and transport insets',
    (t) async {
      init();
      seed(1);
      await show(t);
      await tap(t, key('scene-library'));
      for (final size in [const Size(390, 844), const Size(844, 390)]) {
        t.view.physicalSize = size;
        await t.pumpAndSettle();
        expect(t.widget<NoteStaff>(find.byType(NoteStaff)).height, 12 * 3.5);
        expect(
          t.getSize(find.byType(NoteStaff)).width,
          closeTo((size.width - 48 - 80) / 3, .001),
        );
        expect(t.getCenter(key('scene-play')).dx, size.width / 2 - 8);
        expect(key('scene-controls-menu').hitTestable(), findsOneWidget);
      }
    },
  );

  testWidgets(
    'Editing and copying a stored scene use its saved music, not unsaved changes',
    (t) async {
      init();
      seed(2);
      c.setTempo(c.tempo.change(bpm: 145));
      await show(t);
      await tap(t, key('scene-library'));
      expect(key('scene-active'), findsNothing);
      await menu(t, 'scene-2-menu', 'Edit');
      expect(find.text('Edit scene'), findsOneWidget);
      await t.enterText(key('scene-name'), 'Intro');
      await tap(t, key('scene-name-save'));
      expect(c.activeScene!.title, 'Intro');
      expect(c.tempo.bpm, 145);
      expect(c.sceneModified, isTrue);
      await menu(t, 'scene-1-menu', 'Copy');
      expect(find.text('Copy scene'), findsOneWidget);
      await t.enterText(key('scene-name'), 'Verse');
      await tap(t, key('scene-name-save'));
      expect(c.scenes.map((s) => s.title), ['Part 1', 'Verse', 'Intro']);
      expect(c.activeScene!.id, 2);
      expect(c.scenes[1].snapshot.bpm, 101);
      await tap(t, key('scene-3'));
      expect(c.tempo.bpm, 101);
      await menu(t, 'scene-3-menu', 'Delete');
      expect(c.activeScene, isNull);
      expect(c.scenes.length, 2);
      expect(find.text('1 item deleted'), findsOneWidget);
      await tap(t, find.text('Undo'));
      expect(c.activeScene!.id, 3);
      expect(c.scenes.map((s) => s.id), [1, 3, 2]);
      await c.flush();
    },
  );

  testWidgets(
    'Long press selects multiple rows, moves them as blocks, clears on back and undoes batch deletions',
    (t) async {
      init();
      seed(5);
      await show(t);
      await tap(t, key('scene-library'));
      await t.longPress(key('scene-2'));
      await t.pumpAndSettle();
      await tap(t, key('scene-3'));
      await tap(t, key('scene-5'));
      expect(find.text('3'), findsOneWidget);
      expect(key('selected-2'), findsOneWidget);
      expect(c.activeScene!.id, 5);
      await tap(t, key('scenes-up'));
      expect(c.scenes.map((s) => s.id), [2, 3, 1, 5, 4]);
      await tap(t, key('scenes-up'));
      expect(c.scenes.map((s) => s.id), [2, 3, 5, 1, 4]);
      await tap(t, key('scenes-down'));
      expect(c.scenes.map((s) => s.id), [1, 2, 3, 5, 4]);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.text('Scenes'), findsOneWidget);
      expect(key('scenes-up'), findsNothing);
      await t.longPress(key('scene-5'));
      await t.pumpAndSettle();
      await tap(t, key('scene-2'));
      await menu(t, 'scenes-menu', 'Delete items');
      expect(c.scenes.map((s) => s.id), [1, 3, 4]);
      expect(c.activeScene, isNull);
      expect(find.text('2 items deleted'), findsOneWidget);
      await tap(t, find.text('Undo'));
      expect(c.scenes.map((s) => s.id), [1, 2, 3, 5, 4]);
      await menu(t, 'scenes-menu', 'Delete items');
      expect(c.scenes, isEmpty);
      expect(find.text('Currently no saved scenes.'), findsOneWidget);
      await tap(t, find.text('Undo'));
      await c.flush();
      final restored = MetronomeController();
      addTearDown(restored.dispose);
      await restored.load();
      expect(restored.scenes.map((s) => s.id), [1, 2, 3, 5, 4]);
      expect(restored.activeScene!.id, 5);
    },
  );

  test(
    'Undo preserves new scenes, later changes and playback selection',
    () async {
      init();
      seed(3);
      final removed = c.deleteScenes({1, 3});
      c.renameScene(2, 'Revised');
      c.saveScene('Added', c.snapshot());
      c.togglePlay();
      c.undoSceneDeletion(removed);
      expect(c.scenes.map((s) => s.title), [
        'Part 1',
        'Revised',
        'Part 3',
        'Added',
      ]);
      expect(c.activeScene!.title, 'Added');
      expect(audio.starts.length, 1);
      expect(c.playing, isTrue);
      await c.flush();
    },
  );

  test(
    'A damaged practice cannot erase a valid library on the next save',
    () async {
      init();
      c.setTempo(c.tempo.change(bpm: 142));
      c.saveScene('Kept', c.snapshot());
      await c.flush();
      const key = MetronomeController.preferencesKey;
      final prefs = await SharedPreferences.getInstance();
      final data = jsonDecode(prefs.getString(key)!);
      data['collapsed'] = ['invalid'];
      await prefs.setString(key, jsonEncode(data));
      final recovered = MetronomeController();
      addTearDown(recovered.dispose);
      await recovered.load();
      expect(recovered.failure, MetroFailure.preferences);
      expect(recovered.tempo.bpm, 100);
      expect(recovered.activeScene, isNull);
      expect(recovered.scenes.single.title, 'Kept');
      recovered.saveScene('Second', recovered.snapshot());
      await recovered.flush();
      final reopened = MetronomeController();
      addTearDown(reopened.dispose);
      await reopened.load();
      expect(reopened.failure, isNull);
      expect(reopened.scenes.map((s) => s.id), [1, 2]);
      reopened.selectScene(1);
      expect(reopened.tempo.bpm, 142);
      await reopened.flush();
    },
  );

  test(
    'Unknown scene display preferences keep the practice and selection',
    () async {
      init();
      c.setTempo(c.tempo.change(bpm: 143));
      c.saveScene('Kept', c.snapshot());
      await c.flush();
      const key = MetronomeController.preferencesKey;
      final prefs = await SharedPreferences.getInstance();
      final data = jsonDecode(prefs.getString(key)!);
      data['sceneStyle'] = 'unavailable';
      data['compactScenes'] = 1;
      await prefs.setString(key, jsonEncode(data));
      final restored = MetronomeController();
      addTearDown(restored.dispose);
      await restored.load();
      expect(restored.activeScene?.title, 'Kept');
      expect(restored.tempo.bpm, 143);
      expect(restored.sceneStyle, isNull);
      expect(restored.compactScenes, isFalse);
    },
  );

  test(
    'Corrupt scene IDs do not partially replace the current practice',
    () async {
      init();
      seed(2);
      await c.flush();
      final prefs = await SharedPreferences.getInstance();
      final json = jsonDecode(
        prefs.getString(MetronomeController.preferencesKey)!,
      );
      json['scenes'][1]['id'] = 1;
      await prefs.setString(
        MetronomeController.preferencesKey,
        jsonEncode(json),
      );
      final restored = MetronomeController();
      addTearDown(restored.dispose);
      await restored.load();
      expect(restored.failure, MetroFailure.preferences);
      expect(restored.scenes, isEmpty);
      expect(restored.tempo.bpm, 100);
    },
  );

  Future<void> showLibrary(
    WidgetTester t,
    _Files files, {
    Locale? locale,
  }) async {
    await t.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ScenesScreen(controller: c, files: files),
      ),
    );
    await t.pumpAndSettle();
  }

  testWidgets(
    'Chinese scene file actions use scene labels on a narrow display',
    (t) async {
      init();
      t.view.physicalSize = const Size(320, 568);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      await showLibrary(t, _Files(), locale: const Locale('zh'));
      await tap(t, key('scenes-menu'));
      expect(find.text('分享场景'), findsOneWidget);
      expect(find.text('从文件加载场景'), findsOneWidget);
      await tap(t, find.text('保存场景到文件'));
      expect(find.text('没有可以保存的场景。'), findsOneWidget);
    },
  );

  testWidgets(
    'Export and native share write only the selected items in list order, otherwise all',
    (t) async {
      init();
      seed(3);
      final files = _Files();
      await showLibrary(t, files);
      await t.longPress(key('scene-3'));
      await t.pumpAndSettle();
      await tap(t, key('scene-1'));
      await menu(t, 'scenes-menu', 'Save items to file');
      expect(SceneIO.deserialize(files.written!).map((s) => s.title), [
        'Part 1',
        'Part 3',
      ]);
      expect(key('scenes-up'), findsNothing);
      await menu(t, 'scenes-menu', 'Save items to file');
      expect(SceneIO.deserialize(files.written!).length, 3);
      await t.longPress(key('scene-2'));
      await t.pumpAndSettle();
      const channel = MethodChannel('de.moekadu.tuner/platform');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      MethodCall? shared;
      messenger.setMockMethodCallHandler(channel, (call) async {
        shared = call;
        return true;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      await menu(t, 'scenes-menu', 'Share items');
      expect(shared!.method, 'shareFile');
      expect(shared!.arguments['fileName'], 'metronome-scenes.txt');
      expect(shared!.arguments['mimeType'], 'text/plain');
      final data = utf8.decode(shared!.arguments['bytes']);
      expect(SceneIO.deserialize(data).single.title, 'Part 2');
      expect(key('scenes-up'), findsNothing);
      expect(c.activeScene!.title, 'Part 3');
    },
  );

  testWidgets(
    'Cancel and storage errors preserve selection and the saved library',
    (t) async {
      init();
      seed(2);
      final files = _Files()..uri = null;
      await showLibrary(t, files);
      await t.longPress(key('scene-1'));
      await t.pumpAndSettle();
      await menu(t, 'scenes-menu', 'Save items to file');
      expect(key('selected-1'), findsOneWidget);
      await menu(t, 'scenes-menu', 'Load items from file');
      expect(key('selected-1'), findsOneWidget);
      files.fail = true;
      await menu(t, 'scenes-menu', 'Save items to file');
      expect(find.text('Failed to write items to file'), findsOneWidget);
      expect(key('selected-1'), findsOneWidget);
      expect(c.scenes.length, 2);
    },
  );

  testWidgets(
    'File picker rejects empty and damaged archives and appends fresh IDs on repeat import',
    (t) async {
      init();
      seed(1);
      final files = _Files();
      await showLibrary(t, files);
      Future<void> load(String text) async {
        files.next = (
          name: 'practice.txt',
          bytes: Uint8List.fromList(utf8.encode(text)),
        );
        await menu(t, 'scenes-menu', 'Load items from file');
      }

      await load('');
      expect(find.text('File is empty: practice.txt'), findsOneWidget);
      await t.pump(const Duration(seconds: 5));
      await t.pumpAndSettle();
      final archive = SceneIO.serialize(c.scenes);
      await load(archive.substring(0, archive.length - 1));
      expect(find.text('File is invalid: practice.txt'), findsOneWidget);
      expect(c.scenes.length, 1);
      await t.pump(const Duration(seconds: 5));
      await t.pumpAndSettle();
      await t.longPress(key('scene-1'));
      await t.pumpAndSettle();
      await load(archive);
      expect(find.text('Loading 1 scene.'), findsOneWidget);
      expect(key('scenes-up'), findsNothing);
      await load(archive);
      expect(c.scenes.map((s) => s.id), [1, 2, 3]);
      expect(c.activeScene!.id, 1);
      final restored = MetronomeController();
      addTearDown(restored.dispose);
      await restored.load();
      expect(restored.scenes.length, 3);
      expect(restored.playing, isFalse);
      expect(restored.activeScene!.id, 1);
    },
  );

  testWidgets('No scenes means no empty files or share requests', (t) async {
    init();
    final files = _Files();
    await showLibrary(t, files);
    await menu(t, 'scenes-menu', 'Save items to file');
    expect(files.written, isNull);
    expect(find.text('There are no items which can be saved.'), findsOneWidget);
    await t.pump(const Duration(seconds: 5));
    await t.pumpAndSettle();
    await menu(t, 'scenes-menu', 'Share items');
    expect(find.text('There are no items to share.'), findsOneWidget);
  });
}
