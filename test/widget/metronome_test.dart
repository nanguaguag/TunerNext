import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tuner_flutter/audio/metronome_mixer.dart';
import 'package:tuner_flutter/audio/metronome_player.dart';
import 'package:tuner_flutter/audio/metronome_transport.dart';
import 'package:tuner_flutter/domain/metronome/rhythm.dart';
import 'package:tuner_flutter/domain/metronome/sound_bank.dart';
import 'package:tuner_flutter/data/preferences/app_preferences.dart';
import 'package:tuner_flutter/l10n/app_localizations.dart';
import 'package:tuner_flutter/main.dart';
import 'package:tuner_flutter/state/metronome_controller.dart';
import 'package:tuner_flutter/ui/metronome/metronome_screen.dart';
import 'package:tuner_flutter/ui/metronome/metronome_settings.dart';
import 'package:tuner_flutter/ui/metronome/note_staff.dart';
import 'package:tuner_flutter/ui/metronome/practice_tabs.dart';
import 'package:tuner_flutter/ui/metronome/rhythm_editor.dart';
import 'package:tuner_flutter/ui/screens/instrument_tuner_screen.dart';
import 'package:tuner_flutter/ui/screens/scientific_tuner_screen.dart';

class _Output implements MetronomeOutput {
  @override
  void setBank(Map<Drum, Float32List> samples) {}

  int starts = 0;
  bool prepared = false;
  @override
  void prepare() => prepared = true;

  Score? last;
  late void Function(Playhead) report;
  double volumeScaling = 1;
  @override
  void setVolume(double scaling) => volumeScaling = scaling;

  final previews = <Drum>[];
  final previewVolumes = <double>[];
  Completer<void>? _done;
  bool fail = false;
  bool get running => _done != null;
  @override
  Future<void> play(
    Score score,
    void Function(Playhead) onPosition, {
    bool once = false,
    Float32List? preview,
  }) async {
    if (fail) throw StateError('Audio unavailable');
    if (once) {
      previewVolumes.add(volumeScaling);
      previews.add(score.rhythm.lines.single.single.sound);
      return;
    }
    final done = _done = Completer<void>();
    prepared = false;
    starts++;
    last = score;
    report = onPosition;
    onPosition(
      Playhead(
        bpm: score.tempo.bpm,
        tempoRevision: score.tempoRevision,
        beat: 1,
        column: 0,
        fraction: .25,
        muteCountdowns: const <int, int>{},
      ),
    );
    await done.future;
  }

  @override
  Future<void> stop() async {
    prepared = false;
    _done?.complete();
    _done = null;
  }

  @override
  void update(Score score) {
    last = score;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  // The scene card puts Add effect just below the viewport on short phones.
  Finder key(String name) =>
      find.byKey(Key(name), skipOffstage: name != 'add-effect');
  Future<void> tap(WidgetTester tester, Finder where) async {
    await tester.ensureVisible(where);
    // Wait for the viewport to lay out the target at its new scroll offset.
    await tester.pumpAndSettle();
    await tester.tap(where);
    await tester.pumpAndSettle();
  }

  Future<MetronomeController> enter(
    WidgetTester tester,
    _Output output, {
    Size size = const Size(390, 844),
    MetronomeTransport? transport,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: PracticeTabs(
            tuner: const Scaffold(body: Text('Microphone')),
            output: output,
            transport: transport,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tap(tester, key('metronome-tab'));
    return tester
        .widget<MetronomeScreen>(find.byType(MetronomeScreen))
        .controller;
  }

  test(
    'Bundled original 48 kHz bank decodes and renders non-silent PCM',
    () async {
      final bank = await MetronomePlayer.loadBank();
      expect(bank.keys, containsAll(Drum.values));
      for (final d in Drum.values) {
        final pcm = MetronomeMixer(
          Rhythm([
            [RhythmNote(sound: d)],
          ]),
          const Tempo(),
          bank,
          once: true,
        ).render(48000);
        expect(pcm.any((v) => v != 0), d != Drum.rest, reason: d.name);
      }
    },
  );

  testWidgets(
    'Real app tabs retain the current tuner mode and use Android back',
    (tester) async {
      await tester.pumpWidget(const ProviderScope(child: TunerApp()));
      await tester.pumpAndSettle();
      expect(find.byType(InstrumentTunerScreen), findsOneWidget);
      await tap(tester, find.byIcon(Icons.analytics_outlined));
      await tap(tester, key('metronome-tab'));
      expect(find.text('100 bpm'), findsOneWidget);
      expect(find.byType(ScientificTunerScreen), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(ScientificTunerScreen), findsOneWidget);
    },
  );

  testWidgets(
    'Rotation restores a visible keyboard once and respects manual dismissal',
    (tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      final c = await enter(tester, _Output());
      addTearDown(tester.view.resetViewInsets);
      await tap(tester, key('bpm'));
      final field = find.byType(TextField);
      await tester.enterText(field, '127');
      final controller = tester.widget<TextField>(field).controller!;
      controller.selection = const TextSelection.collapsed(offset: 1);
      expect(tester.testTextInput.isVisible, isTrue);
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      await tester.pumpAndSettle();

      // Android can animate the landscape IME out after the size change,
      // even while the same EditableText still owns the input connection.
      tester.view.physicalSize = const Size(844, 390);
      tester.view.viewInsets = const FakeViewPadding(bottom: 180);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      tester.testTextInput.hide();
      tester.view.viewInsets = FakeViewPadding.zero;
      await tester.pumpAndSettle();
      expect(tester.testTextInput.isVisible, isTrue);
      expect(tester.widget<TextField>(field).controller, same(controller));
      expect(controller.text, '127');
      expect(controller.selection, const TextSelection.collapsed(offset: 1));

      tester.view.viewInsets = const FakeViewPadding(bottom: 224);
      await tester.pumpAndSettle();
      final dialog = tester.getRect(
        find.ancestor(of: field, matching: find.byType(SingleChildScrollView)),
      );
      final title = tester.getRect(find.text('Beats per minute'));
      expect(title.top, greaterThanOrEqualTo(dialog.top));
      expect(title.bottom, lessThanOrEqualTo(tester.getRect(field).top));
      expect(tester.getRect(field).bottom, lessThanOrEqualTo(dialog.bottom));
      expect(field.hitTestable(), findsOneWidget);
      expect(find.text('Confirm').hitTestable(), findsOneWidget);
      tester.testTextInput.hide();
      tester.view.viewInsets = FakeViewPadding.zero;
      await tester.pumpAndSettle();
      expect(tester.testTextInput.isVisible, isFalse);
      tester.view.physicalSize = const Size(390, 844);
      await tester.pumpAndSettle();
      expect(tester.testTextInput.isVisible, isFalse);
      await tap(tester, find.text('Confirm'));
      expect(c.tempo.bpm, 127);
      await tap(tester, key('tuner-tab'));
    },
  );

  testWidgets(
    'Live playback, BPM validation, note units, settings and persistence',
    (tester) async {
      final output = _Output();
      final c = await enter(tester, output);
      await tap(tester, key('metro-play'));
      expect(output.running, isTrue);
      expect(c.position.value!.beat, 1);
      final target = tester.getCenter(key('tap-tempo'));
      for (final ms in [1000, 1500, 2000]) {
        final pointer = await tester.createGesture();
        await pointer.down(target, timeStamp: Duration(milliseconds: ms));
        await pointer.up(timeStamp: Duration(milliseconds: ms + 10));
        await tester.pump(const Duration(milliseconds: 500));
      }
      expect(output.last!.tempo.bpm, 120);
      expect(output.last!.syncMicros, 500000);
      await tap(tester, key('bpm'));
      await tester.enterText(find.byType(TextField), '100');
      await tester.pump();
      await tap(tester, find.text('Confirm'));
      await tap(tester, key('speed-1'));
      expect(output.last!.tempo.bpm, 101);
      await tap(tester, key('speed--1'));
      expect(output.last!.tempo.bpm, 100);
      await tap(tester, key('bpm'));
      await tester.enterText(find.byType(TextField), 'NaN');
      await tester.pump();
      expect(
        tester
            .widget<TextButton>(find.widgetWithText(TextButton, 'Confirm'))
            .onPressed,
        isNull,
      );
      await tester.enterText(find.byType(TextField), '133,5');
      await tester.pump();
      await tap(tester, find.text('Confirm'));
      expect(output.last!.tempo.bpm, 134);
      await tap(tester, key('beat-note'));
      await tap(tester, find.text('Eighth'));
      expect(output.last!.tempo.beat, NoteValue.eighth);
      await tap(tester, key('settings-tab'));
      await tester.scrollUntilVisible(
        find.text('Speed limits'),
        300,
        scrollable: find.byType(Scrollable).last,
      );
      await tap(tester, find.text('Speed limits'));
      await tester.enterText(find.byType(TextField).last, '3');
      await tester.pump();
      expect(
        tester
            .widget<TextButton>(find.widgetWithText(TextButton, 'Confirm'))
            .onPressed,
        isNull,
      );
      await tester.enterText(find.byType(TextField).last, '120');
      await tester.pump();
      await tap(tester, find.text('Confirm'));
      expect(c.tempo.bpm, 120);
      await tester.ensureVisible(key('tempo-step'));
      await tester.tapAt(
        tester.getCenter(key('tempo-step')) - const Offset(56, 0),
      );
      await tester.pumpAndSettle();
      expect(c.tempo.step, lessThan(1));
      await tap(tester, key('metronome-tab'));
      await tap(tester, key('play-menu'));
      await tap(tester, find.text('Tick visualization'));
      await tap(tester, find.text('Bounce'));
      expect(c.style, TickStyle.bounce);
      await tap(tester, key('tuner-tab'));
      expect(output.running, isFalse);
      final restored = MetronomeController();
      await restored.load();
      expect(restored.failure, isNull);
      expect(restored.style, TickStyle.bounce);
      expect(restored.tempo.bpm, 120);
      expect(restored.tempo.beat, NoteValue.eighth);
      expect(restored.tempo.step, c.tempo.step);
      restored.dispose();
    },
  );

  testWidgets(
    'Rhythm selection keeps the side and bottom insets in both orientations',
    (tester) async {
      await enter(tester, _Output());
      await tap(tester, key('edit-rhythm'));
      await tap(tester, find.byTooltip('Add note'));
      await tap(tester, find.byTooltip('Select or clear line'));
      for (final size in [const Size(390, 844), const Size(844, 390)]) {
        tester.view.physicalSize = size;
        await tester.pumpAndSettle();
        final button = tester.getRect(
          find
              .ancestor(
                of: find.text('2 selected'),
                matching: find.bySubtype<FilledButton>(),
              )
              .first,
        );
        final list = tester.getRect(find.byType(ListView));
        expect(button.left, list.left + 16);
        expect(button.right, list.right - 16);
        final line = tester.getRect(find.widgetWithText(Row, 'Line 1').first);
        expect(line.top, button.bottom + 8);
      }
      await tap(tester, find.text('2 selected'));
      expect(find.text('2 selected'), findsNothing);
    },
  );

  testWidgets(
    'Rhythm editor auditions, previews, edits a selection, saves and discards drafts',
    (tester) async {
      final output = _Output();
      final c = await enter(tester, output);
      await tap(tester, key('edit-rhythm'));
      expect(find.byType(RhythmEditor), findsOneWidget);
      final selector = tester.widget<NoteStaff>(find.byType(NoteStaff).first);
      await tap(tester, find.byKey(ValueKey(selector.notes[1])));
      expect(output.previews, [Drum.snare]);
      await tap(tester, key('eighth'));
      await tap(tester, key('triplet'));
      await tap(tester, find.byTooltip('Add note'));
      await tap(tester, find.byTooltip('Add note'));
      await tap(tester, find.byTooltip('Select or clear line'));
      expect(find.text('3 selected'), findsOneWidget);
      await tap(tester, find.byTooltip('Volume 0%'));
      expect(c.activeRhythm.lines.first.every((n) => n.volume == 0), isTrue);
      await tap(tester, find.byTooltip('Volume 100%'));
      await tap(tester, find.text('3 selected'));
      await tap(tester, find.text('Add noteline'));
      await tap(tester, key('quarter'));
      await tap(tester, key('normal'));
      await tap(tester, find.byTooltip('Play'));
      expect(output.last!.rhythm.lines, hasLength(2));
      expect(c.rhythm.lines, hasLength(1));
      await tap(tester, find.text('Reset'));
      expect(output.last!.rhythm.lines, hasLength(1));
      await tap(tester, find.text('Undo'));
      expect(output.last!.rhythm.lines, hasLength(2));
      await tap(tester, find.text('Save'));
      expect(c.rhythm.lines.first, hasLength(3));
      expect(
        c.rhythm.lines.first.every(
          (n) =>
              n.sound == Drum.snare &&
              n.tuplet == Tuplet.triplet &&
              n.volume == 1,
        ),
        isTrue,
      );
      expect(c.rhythm.ticks, [0, 20, 40]);
      await tap(tester, key('edit-rhythm'));
      await tap(tester, find.byTooltip('Delete note').first);
      expect(output.last!.rhythm.lines.first, hasLength(2));
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(output.last!.rhythm.lines.first, hasLength(3));
      await tap(tester, key('tuner-tab'));
      final restored = MetronomeController();
      await restored.load();
      expect(restored.rhythm.ticks, [0, 20, 40]);
      expect(restored.rhythm.lines.last.single.value, NoteValue.quarter);
      restored.dispose();
    },
  );

  testWidgets(
    'Dragging a note across two columns and back follows the pointer',
    (tester) async {
      final c = await enter(tester, _Output());
      const first = RhythmNote(sound: Drum.bass, volume: .25);
      const second = RhythmNote(sound: Drum.sticks);
      const third = RhythmNote(sound: Drum.claves, volume: .75);
      c.finishEdit(
        Rhythm([
          [first, second, third],
        ]),
      );
      await tester.pump();
      await tap(tester, key('edit-rhythm'));
      final notes = [first, second, third];
      final centers = [
        for (final note in notes) tester.getCenter(find.byKey(ValueKey(note))),
      ];
      final drag = await tester.startGesture(centers.first);
      await drag.moveBy(const Offset(24, 0));
      await tester.pump();
      await drag.moveTo(centers[1]);
      await tester.pump();
      expect(c.activeRhythm.lines.single, [second, first, third]);
      await drag.moveTo(centers[2]);
      await tester.pump();
      expect(c.activeRhythm.lines.single, [second, third, first]);
      await drag.moveTo(centers[1]);
      await drag.up();
      await tester.pumpAndSettle();
      expect(c.activeRhythm.lines.single, [second, first, third]);
      await tap(tester, find.byKey(const ValueKey(first)));
      await tester.longPress(find.byKey(const ValueKey(third)));
      await tester.pumpAndSettle();
      expect(find.text('2 selected'), findsOneWidget);
      expect(tester.widget<Slider>(key('volume')).value, .5);
      await tap(tester, key('quintuplet'));
      await tap(tester, find.byTooltip('Volume 0%'));
      await tap(tester, find.text('Save'));
      final result = c.rhythm.lines.single;
      expect(result.map((n) => n.sound), [Drum.sticks, Drum.bass, Drum.claves]);
      expect(result.map((n) => n.volume), [1, 0, 0]);
      expect(result.map((n) => n.tuplet), [
        Tuplet.normal,
        Tuplet.quintuplet,
        Tuplet.quintuplet,
      ]);
    },
  );

  testWidgets(
    'Compact screen can delete the last line, undo and resume preview',
    (tester) async {
      final output = _Output();
      final c = await enter(tester, output, size: const Size(320, 568));
      await tap(tester, key('edit-rhythm'));
      await tap(tester, find.byTooltip('Add note'));
      await tap(tester, find.byTooltip('Play'));
      expect(output.running, isTrue);
      await tap(tester, find.byType(PopupMenuButton<bool>));
      await tap(tester, find.text('Delete'));
      expect(c.activeRhythm.lines, isEmpty);
      expect(output.running, isFalse);
      expect(
        tester
            .widget<TextButton>(find.widgetWithText(TextButton, 'Save'))
            .onPressed,
        isNull,
      );
      await tap(tester, find.text('Undo'));
      expect(c.activeRhythm.lines.single, hasLength(2));
      await tap(tester, find.byTooltip('Play'));
      await tap(tester, find.text('Save'));
      expect(output.running, isTrue);
      await tester.ensureVisible(key('edit-rhythm'));
      await tester.pumpAndSettle();
      final marker = key('metro-position');
      final staff = tester.getRect(find.byType(NoteStaff));
      expect(tester.getCenter(marker).dx, staff.left + staff.width / 4);
      c.position.value = Playhead(
        bpm: c.tempo.bpm,
        beat: 1,
        column: 1,
        fraction: .1,
        muteCountdowns: const <int, int>{},
      );
      await tester.pump();
      expect(tester.getCenter(marker).dx, staff.right - staff.width / 4);
      await tap(tester, key('metro-play'));
      expect(marker, findsNothing);
    },
  );

  testWidgets('Invalid stored panel data cannot partially restore the tempo', (
    tester,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      MetronomeController.preferencesKey,
      jsonEncode({
        'lines': Rhythm.initial().lines,
        'panels': ['speed', 'play', 'rhythm'],
        'min': 20.0,
        'max': 400.0,
        'step': 1.0,
        'bpm': 199.0,
        'beat': 'eighth',
        'sensitivity': 6,
        'style': 'blink',
        'collapsed': ['missing-panel'],
      }),
    );
    final c = await enter(tester, _Output());
    expect(c.failure, MetroFailure.preferences);
    expect(c.tempo.bpm, 100);
    expect(c.tempo.beat, NoteValue.quarter);
    expect(c.style, TickStyle.alternate);
    expect(c.panels, MetroPanel.values);
    await tap(tester, key('metro-play'));
    expect(c.failure, MetroFailure.preferences);
    await tap(tester, key('speed-1'));
    await tap(tester, key('tuner-tab'));
    expect(c.failure, isNull);
    final restored = MetronomeController();
    await restored.load();
    expect(restored.failure, isNull);
    expect(restored.tempo.bpm, 101);
    restored.dispose();
  });

  testWidgets(
    'Volume adds immediately and its live slider does not replace the score',
    (tester) async {
      final output = _Output();
      final c = await enter(tester, output);
      await tap(tester, key('metro-play'));
      final score = output.last;
      await tap(tester, key('add-effect'));
      expect(key('add-random-mute'), findsOneWidget);
      await tap(tester, key('add-volume'));
      expect(find.byType(AlertDialog), findsNothing);
      expect(c.volumes.single.enabled, isTrue);
      expect(c.volumes.single.volume, 1);
      expect(find.text('100 %'), findsOneWidget);
      final slider = key('volume-1-slider');
      expect(tester.widget<Slider>(slider).divisions, isNull);
      await tap(tester, slider);
      expect(output.volumeScaling, .5);
      expect(find.text('50 %'), findsOneWidget);
      final bounds = tester.getRect(slider);
      await tester.tapAt(bounds.centerLeft + const Offset(1, 0));
      await tester.pumpAndSettle();
      expect(find.text('0 %'), findsOneWidget);
      expect(output.volumeScaling, 0);
      expect(tester.getRect(slider), bounds);
      await tester.dragFrom(
        bounds.centerLeft + const Offset(1, 0),
        Offset(bounds.width - 2, 0),
      );
      await tester.pumpAndSettle();
      expect(output.volumeScaling, 1);
      expect(c.rhythm.lines.single.single.volume, 1);
      expect(output.last, score);
      expect(output.running, isTrue);
      await tap(tester, key('tuner-tab'));
    },
  );

  testWidgets(
    'Volume dialog commits on confirm only and preserves the disabled switch',
    (tester) async {
      final output = _Output();
      final c = await enter(tester, output, size: const Size(320, 568));
      await tap(tester, key('add-effect'));
      await tap(tester, key('add-volume'));
      await tap(tester, find.text('Volume'));
      await tap(tester, key('volume-dialog-slider'));
      expect(find.text('50 %'), findsOneWidget);
      expect(c.volumeScaling, 1);
      await tap(tester, find.text('Cancel'));
      expect(c.volumes.single.volume, 1);
      await tap(tester, key('volume-1-switch'));
      expect(tester.widget<Slider>(key('volume-1-slider')).onChanged, isNull);
      await tap(tester, find.text('Volume'));
      await tap(tester, key('volume-dialog-slider'));
      await tap(tester, key('volume-confirm'));
      expect(c.volumes.single.volume, .5);
      expect(c.volumes.single.enabled, isFalse);
      expect(output.volumeScaling, 1);
      await tap(tester, key('volume-1-switch'));
      expect(output.volumeScaling, .5);
      await tap(tester, key('volume-1-menu'));
      await tap(tester, find.text('Minimize'));
      expect(find.text('Volume, 50 %'), findsOneWidget);
      expect(key('volume-1-slider'), findsNothing);
      await tap(tester, key('volume-1'));
      final slider = key('volume-dialog-slider');
      expect(tester.widget<Slider>(slider).value, .5);
      await tester.tapAt(
        tester.getRect(slider).centerLeft + const Offset(1, 0),
      );
      await tester.pumpAndSettle();
      expect(output.volumeScaling, .5);
      await tap(tester, key('volume-confirm'));
      expect(output.volumeScaling, 0);
      expect(find.text('Volume, 0 %'), findsOneWidget);
      await tap(tester, key('volume-1-menu'));
      await tap(tester, find.text('Maximize'));
      expect(tester.widget<Slider>(key('volume-1-slider')).value, 0);
      await tap(tester, key('tuner-tab'));
    },
  );

  testWidgets(
    'Mixed volume and mute cards restore order and scale both preview and play',
    (tester) async {
      final c = await enter(tester, _Output(), size: const Size(740, 360));
      await tap(tester, key('add-effect'));
      await tap(tester, key('add-volume'));
      await tap(tester, key('volume-1-slider'));
      await tap(tester, key('add-effect'));
      await tap(tester, key('add-random-mute'));
      await tap(tester, key('mute-confirm'));
      await tap(tester, key('add-effect'));
      await tap(tester, key('add-volume'));
      await tap(tester, key('volume-3-slider'));
      expect(c.volumeScaling, .25);
      await tap(tester, key('volume-3-menu'));
      await tap(tester, find.text('Move up'));
      await tap(tester, key('volume-3-switch'));
      await tap(tester, key('volume-3-menu'));
      await tap(tester, find.text('Minimize'));
      await tap(tester, key('tuner-tab'));
      final output = _Output();
      final restored = MetronomeController(output: output);
      await restored.load();
      expect(restored.failure, isNull);
      expect(restored.panels.map((p) => p.storageKey), [
        'play',
        'speed',
        'rhythm',
        'volume-1',
        'volume-3',
        'mute-2',
      ]);
      expect(restored.collapsed.single.storageKey, 'volume-3');
      expect(restored.volumes.map((e) => e.enabled), [true, false]);
      expect(restored.volumeScaling, .5);
      restored.audition(const RhythmNote());
      await tester.pump();
      expect(output.previewVolumes, [.5]);
      restored.togglePlay();
      expect(output.volumeScaling, .5);
      expect(output.last!.mutes.single.id, 2);
      restored.addVolume();
      expect(restored.volumes.last.id, 4);
      await restored.stop();
      await restored.flush();
      restored.dispose();
    },
  );

  testWidgets(
    'Deleting a live volume card restores gain and leaves random mute active',
    (tester) async {
      final output = _Output();
      final c = await enter(tester, output);
      await tap(tester, key('add-effect'));
      await tap(tester, key('add-random-mute'));
      await tap(tester, key('mute-confirm'));
      await tap(tester, key('metro-play'));
      await tap(tester, key('add-effect'));
      await tap(tester, key('add-volume'));
      await tap(tester, key('volume-2-slider'));
      expect(output.volumeScaling, .5);
      await tap(tester, key('volume-2-menu'));
      await tap(tester, find.text('Delete'));
      expect(output.volumeScaling, 1);
      expect(output.last!.mutes.single.enabled, isTrue);
      expect(c.volumes, isEmpty);
      expect(c.playing, isTrue);
      await tap(tester, key('tuner-tab'));
    },
  );

  testWidgets(
    'Speed dialog uses the current settings and separates warnings from errors',
    (tester) async {
      final c = await enter(tester, _Output());
      c.setTempo(c.tempo.change(step: .5, min: 30, max: 240));
      await tap(tester, key('add-effect'));
      await tap(tester, key('add-speed-effect'));
      String text(String field) =>
          tester.widget<TextField>(key(field)).controller!.text;
      expect(text('speed-delta'), '0.5');
      expect(text('speed-every'), '1');
      expect(text('speed-limit'), '240');
      expect(tester.widget<CheckboxListTile>(key('speed-stop')).value, isFalse);
      final confirm = key('speed-confirm');
      for (final field in ['speed-delta', 'speed-limit', 'speed-every']) {
        final old = text(field);
        final invalid = field == 'speed-every'
            ? ['', '0', '-1', '2147483648', '2.5']
            : ['', 'NaN', 'Infinity', '1e999', '1,2,3'];
        for (final value in invalid) {
          await tester.enterText(key(field), value);
          await tester.pump();
          expect(tester.widget<TextButton>(confirm).onPressed, isNull);
        }
        await tester.enterText(key(field), old);
      }
      await tester.enterText(key('speed-delta'), '-1,25');
      await tester.enterText(key('speed-limit'), '15.5');
      await tester.enterText(key('speed-every'), '3');
      await tap(tester, key('speed-stop'));
      expect(find.textContaining('not a multiple'), findsOneWidget);
      expect(
        find.textContaining('outside the configured range'),
        findsOneWidget,
      );
      expect(tester.widget<TextButton>(confirm).onPressed, isNotNull);
      expect(c.speeds, isEmpty);
      await tap(tester, confirm);
      expect(c.speeds.single.delta, -1.25);
      expect(c.speeds.single.every, 3);
      expect(c.speeds.single.limit, 15.5);
      expect(c.speeds.single.stopAtLimit, isTrue);
      expect(find.text('-1.25 bpm every 3 cycles'), findsOneWidget);
      expect(find.text('Stop at 15.5 bpm'), findsOneWidget);
      expect(find.text('Playback stops at limit'), findsOneWidget);
      await tap(tester, key('speed-effect-1'));
      await tester.enterText(key('speed-delta'), '2');
      await tap(tester, key('speed-stop'));
      await tap(tester, find.text('Cancel'));
      expect(c.speeds.single.delta, -1.25);
      expect(c.speeds.single.stopAtLimit, isTrue);
      await tap(tester, key('tuner-tab'));
    },
  );

  testWidgets(
    'Live speed cards follow played BPM, ignore stale changes and retain the final speed',
    (tester) async {
      final output = _Output();
      final c = await enter(tester, output);
      await tap(tester, key('metro-play'));
      await tap(tester, key('add-effect'));
      await tap(tester, key('add-speed-effect'));
      await tester.enterText(key('speed-limit'), '101');
      await tap(tester, key('speed-stop'));
      await tap(tester, key('speed-confirm'));
      final score = output.last!;
      expect(score.speeds.single.limit, 101);
      final badge = key('speed-effect-1-countdown');
      void report(int revision, double bpm, {bool atLimit = false}) {
        output.report(
          Playhead(
            bpm: bpm,
            tempoRevision: revision,
            beat: 0,
            column: 0,
            fraction: 0,
            speedStates: {1: (atLimit: atLimit, cycles: 1)},
          ),
        );
      }

      report(score.tempoRevision, 100);
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: badge, matching: find.text('1')),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Limit reached'), findsNothing);
      report(score.tempoRevision, 101, atLimit: true);
      await tester.pumpAndSettle();
      expect(c.tempo.bpm, 101);
      expect(find.text('101 bpm'), findsOneWidget);
      expect(identical(output.last, score), isTrue);
      expect(find.bySemanticsLabel('Limit reached'), findsOneWidget);
      expect(
        find.descendant(of: badge, matching: find.text('1')),
        findsOneWidget,
      );
      await tap(tester, key('speed--1'));
      expect(c.tempo.bpm, 100);
      report(score.tempoRevision, 101, atLimit: true);
      await tester.pump();
      expect(c.tempo.bpm, 100);
      report(output.last!.tempoRevision, 101, atLimit: true);
      await output.stop();
      await tester.pumpAndSettle();
      expect(c.playing, isFalse);
      expect(c.position.value, isNull);
      expect(badge, findsNothing);
      expect(c.tempo.bpm, 101);
      await tap(tester, key('tuner-tab'));
      final restored = MetronomeController();
      await restored.load();
      expect(restored.tempo.bpm, 101);
      expect(restored.speeds.single.stopAtLimit, isTrue);
      expect(restored.playing, isFalse);
      restored.dispose();
    },
  );

  testWidgets('A speed step heard during range editing survives confirmation', (
    tester,
  ) async {
    final output = _Output();
    final c = await enter(tester, output);
    c.addSpeed(delta: 10, every: 1, limit: 190, stopAtLimit: false);
    await tester.pumpAndSettle();
    await tap(tester, key('metro-play'));
    await tap(tester, key('settings-tab'));
    await tester.scrollUntilVisible(
      find.text('Speed limits'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tap(tester, find.text('Speed limits'));
    await tester.enterText(find.byType(TextField).last, '150');
    output.report(const Playhead(bpm: 110, column: 0, beat: 1, fraction: 0));
    await tester.pumpAndSettle();
    expect(c.tempo.bpm, 110);
    await tap(tester, find.text('Confirm'));
    expect(output.last!.tempo.max, 150);
    expect(output.last!.tempo.bpm, 110);
    expect(output.last!.speeds.single.limit, 190);
    await tap(tester, key('metronome-tab'));
    await tap(tester, key('tuner-tab'));
  });

  testWidgets(
    'Multiple speed effects preserve ordering, expansion and activation across reload',
    (tester) async {
      final output = _Output();
      final c = await enter(tester, output, size: const Size(740, 360));
      await tap(tester, key('add-effect'));
      await tap(tester, key('add-speed-effect'));
      await tap(tester, find.text('Cancel'));
      expect(c.speeds, isEmpty);
      c.addMute(percent: 50, startCycle: 2);
      c.addVolume();
      await tester.pumpAndSettle();
      for (var i = 0; i < 2; i++) {
        await tap(tester, key('add-effect'));
        await tap(tester, key('add-speed-effect'));
        await tap(tester, key('speed-confirm'));
      }
      await tap(tester, key('metro-play'));
      expect(output.last!.speeds.map((e) => e.id), [3, 4]);
      await tap(tester, key('speed-effect-4-switch'));
      await tap(tester, key('speed-effect-4'));
      await tester.enterText(key('speed-delta'), '+5');
      await tap(tester, key('speed-confirm'));
      expect(output.last!.speeds.last.enabled, isFalse);
      expect(output.last!.speeds.last.delta, 5);
      await tap(tester, key('speed-effect-4-menu'));
      await tap(tester, find.text('Move up'));
      expect(output.last!.speeds.map((e) => e.id), [4, 3]);
      await tap(tester, key('speed-effect-4-menu'));
      await tap(tester, find.text('Minimize'));
      expect(find.text('+5 bpm every cycle'), findsOneWidget);
      await tap(tester, key('tuner-tab'));
      final restored = MetronomeController();
      await restored.load();
      expect(restored.failure, isNull);
      expect(restored.collapsed.single.storageKey, 'speed-effect-4');
      expect(restored.speeds.map((e) => e.id), [4, 3]);
      expect(restored.speeds.map((e) => e.enabled), [false, true]);
      expect(restored.speeds.first.delta, 5);
      restored.addVolume();
      expect(restored.volumes.last.id, 5);
      await restored.flush();
      restored.dispose();
      await tap(tester, key('metronome-tab'));
      await tap(tester, key('metro-play'));
      await tap(tester, key('speed-effect-4-menu'));
      await tap(tester, find.text('Maximize'));
      await tap(tester, key('speed-effect-4-switch'));
      expect(output.last!.speeds.first.enabled, isTrue);
      await tap(tester, key('speed-effect-4-menu'));
      await tap(tester, find.text('Delete'));
      expect(output.last!.speeds.single.id, 3);
      expect(output.last!.mutes.single.id, 1);
      expect(output.running, isTrue);
      await tap(tester, key('tuner-tab'));
    },
  );

  testWidgets(
    'Narrow speed badge fits the target icon and largest stop countdown',
    (tester) async {
      final output = _Output();
      final c = await enter(tester, output, size: const Size(320, 568));
      await tap(tester, key('add-effect'));
      await tap(tester, key('add-speed-effect'));
      await tester.enterText(key('speed-every'), '2147483647');
      await tester.enterText(key('speed-limit'), '100');
      await tap(tester, key('speed-stop'));
      await tap(tester, key('speed-confirm'));
      expect(c.speeds.single.every, 2147483647);
      await tap(tester, key('speed-effect-1-menu'));
      await tap(tester, find.text('Minimize'));
      await tester.drag(find.byType(ListView), const Offset(0, 350));
      await tester.pumpAndSettle();
      await tap(tester, key('metro-play'));
      output.report(
        const Playhead(
          bpm: 100,
          column: 0,
          beat: 0,
          fraction: 0,
          speedStates: {1: (atLimit: true, cycles: 2147483647)},
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(key('speed-effect-1'));
      await tester.pumpAndSettle();
      final digits = tester.getRect(find.text('2147483647'));
      expect(
        digits.right,
        lessThan(tester.getRect(key('speed-effect-1-menu')).left),
      );
      await tap(tester, key('speed-effect-1-switch'));
      expect(key('speed-effect-1-countdown'), findsNothing);
      await tap(tester, key('tuner-tab'));
    },
  );

  testWidgets('Landscape keyboard allows signed decimal entry and submission', (
    tester,
  ) async {
    final c = await enter(tester, _Output(), size: const Size(640, 320));
    await tap(tester, key('add-effect'));
    await tap(tester, key('add-speed-effect'));
    final field = key('speed-delta');
    await tap(tester, field);
    tester.view.viewInsets = const FakeViewPadding(bottom: 180);
    addTearDown(tester.view.resetViewInsets);
    await tester.enterText(field, '-2,5');
    await tester.pumpAndSettle();
    await tester.ensureVisible(field);
    await tester.pumpAndSettle();
    expect(field.hitTestable(), findsOneWidget);
    expect(key('speed-confirm').hitTestable(), findsOneWidget);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    expect(c.speeds.single.delta, -2.5);
    await tap(tester, key('tuner-tab'));
  });

  Future<void> press(WidgetTester tester, String name, int ms) async {
    final pointer = await tester.createGesture();
    await pointer.down(
      tester.getCenter(key(name)),
      timeStamp: Duration(milliseconds: ms),
    );
    await pointer.up(timeStamp: Duration(milliseconds: ms + 5));
    await tester.pump();
  }

  testWidgets(
    'Tap-in menu validates and retains the threshold, including when disabled',
    (tester) async {
      final c = await enter(tester, _Output());
      await tap(tester, key('add-effect'));
      await tap(tester, key('add-tap-in'));
      final panel = c.panels.last as TapInPanel;
      expect(panel.effect.autoStart, isFalse);
      expect(panel.effect.taps, 3);
      expect(key('tap-in-1-switch'), findsNothing);
      Future<void> settings() async {
        await tap(tester, key('tap-in-1-menu'));
        expect(find.text('Minimize'), findsNothing);
        await tap(tester, find.text('Settings').last);
      }

      await settings();
      final count = key('tap-in-cycle');
      final confirm = key('tap-in-confirm');
      expect(count, findsNothing);
      await tap(tester, key('tap-in-auto-start'));
      expect(tester.widget<TextField>(count).controller!.text, '3');
      expect(tester.testTextInput.isVisible, isTrue);
      await tap(tester, find.byTooltip('Delete'));
      expect(tester.widget<TextButton>(confirm).onPressed, isNull);
      for (final text in ['0', '-50', '1.0', '2147483648']) {
        await tester.enterText(count, text);
        await tester.pump();
        expect(tester.widget<TextButton>(confirm).onPressed, isNull);
      }
      await tester.enterText(count, '2147483647');
      await tester.pump();
      expect(tester.widget<TextButton>(confirm).onPressed, isNotNull);
      await tap(tester, find.text('Cancel'));
      expect(panel.effect.autoStart, isFalse);
      await settings();
      await tap(tester, key('tap-in-auto-start'));
      await tester.enterText(count, '2');
      await tap(tester, confirm);
      expect(find.text('Play after 2 taps'), findsOneWidget);
      await settings();
      await tester.enterText(count, '0');
      await tap(tester, key('tap-in-auto-start'));
      await tap(tester, confirm);
      expect(panel.effect.autoStart, isFalse);
      expect(panel.effect.taps, 2);
      await press(tester, 'tap-in-1', 1000);
      await press(tester, 'tap-in-1', 1500);
      expect(find.text('Tap in (2)'), findsOneWidget);
      expect(c.tempo.bpm, 120);
      expect(c.playing, isFalse);
      await tester.pumpAndSettle();
      await tap(tester, key('tuner-tab'));
    },
  );

  testWidgets(
    'Tap-in arms on the penultimate press and starts exactly on the final down',
    (tester) async {
      final out = _Output();
      final c = await enter(tester, out);
      await tap(tester, key('add-effect'));
      await tap(tester, key('add-tap-in'));
      await tap(tester, key('tap-in-1-menu'));
      await tap(tester, find.text('Settings').last);
      await tap(tester, key('tap-in-auto-start'));
      await tap(tester, key('tap-in-confirm'));
      expect(find.text('Play after 3 taps'), findsOneWidget);
      await press(tester, 'tap-in-1', 1000);
      expect(find.text('Play after 2 taps'), findsOneWidget);
      expect(out.prepared, isFalse);
      await press(tester, 'tap-in-1', 1500);
      expect(out.prepared, isTrue);
      expect(c.playing, isFalse);
      expect(c.tempo.bpm, 120);
      await press(tester, 'tap-in-1', 1549);
      expect(find.text('Play after 1 tap'), findsOneWidget);
      final pointer = await tester.createGesture();
      await pointer.down(
        tester.getCenter(key('tap-in-1')),
        timeStamp: const Duration(seconds: 2),
      );
      expect(out.running, isTrue);
      expect(out.last!.tempo.bpm, 120);
      await pointer.up(timeStamp: const Duration(milliseconds: 2010));
      await tester.pump();
      expect(find.text('Tap on for accuracy (0)'), findsOneWidget);
      await press(tester, 'tap-in-1', 2500);
      expect(out.starts, 1);
      expect(out.last!.syncMicros, 500000);
      expect(find.text('Tap on for accuracy (1)'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 768));
      expect(find.text('Tap on for accuracy (1)'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1));
      expect(find.text('Tap on for accuracy (1)'), findsNothing);
      expect(out.running, isTrue);
      await press(tester, 'tap-in-1', 4000);
      await c.stop();
      await press(tester, 'tap-in-1', 4400);
      await press(tester, 'tap-in-1', 4800);
      expect(find.text('Tap in (3)'), findsOneWidget);
      expect(c.playing, isFalse);
      expect(c.tempo.bpm, 150);
      await tap(tester, key('tuner-tab'));
    },
  );

  testWidgets(
    'Tap-in timers cancel on reset, tab changes, inactivity and deletion',
    (tester) async {
      final out = _Output();
      final c = await enter(tester, out);
      c.addTapIn();
      c.editTapIn(c.panels.last as TapInPanel, autoStart: true, taps: 3);
      await tester.pumpAndSettle();
      await tester.ensureVisible(key('tap-in-1'));
      await tester.pumpAndSettle();
      await press(tester, 'tap-in-1', 1000);
      await press(tester, 'tap-in-1', 1500);
      expect(out.prepared, isTrue);
      await press(tester, 'tap-in-1', 1800);
      expect(out.prepared, isFalse);
      expect(find.text('Play after 2 taps'), findsOneWidget);
      await press(tester, 'tap-in-1', 2100);
      expect(out.prepared, isTrue);
      await tester.pump(const Duration(milliseconds: 462));
      expect(out.prepared, isFalse);
      expect(find.text('Play after 3 taps'), findsOneWidget);
      c.editTapIn(c.panels.last as TapInPanel, autoStart: true, taps: 2);
      await tester.pump();
      await press(tester, 'tap-in-1', 3000);
      await tester.pump(const Duration(milliseconds: 4499));
      expect(out.prepared, isTrue);
      await tester.pump(const Duration(milliseconds: 1));
      expect(out.prepared, isFalse);
      await press(tester, 'tap-in-1', 8000);
      await tap(tester, key('tuner-tab'));
      expect(out.prepared, isFalse);
      await tap(tester, key('metronome-tab'));
      await press(tester, 'tap-in-1', 8500);
      expect(out.running, isFalse);
      expect(out.prepared, isTrue);
      await tap(tester, key('tap-in-1-menu'));
      await tap(tester, find.text('Delete'));
      expect(out.prepared, isFalse);
      expect(c.panels.whereType<TapInPanel>(), isEmpty);
      await tap(tester, key('tuner-tab'));
    },
  );

  testWidgets(
    'Independent tap-in panels persist order and settings but no active sequence',
    (tester) async {
      final out = _Output();
      final c = await enter(tester, out, size: const Size(740, 360));
      c.addTapIn();
      c.addTapIn();
      c.editTapIn(c.panels.last as TapInPanel, autoStart: true, taps: 1);
      await tester.pumpAndSettle();
      await tap(tester, key('tap-in-2-menu'));
      await tap(tester, find.text('Move up'));
      await tester.ensureVisible(key('tap-in-1'));
      await tester.pumpAndSettle();
      await press(tester, 'tap-in-1', 1000);
      await press(tester, 'tap-in-2', 1350);
      expect(out.starts, 1);
      expect(out.last!.tempo.bpm, 100);
      expect(find.text('Tap in (1)'), findsOneWidget);
      expect(find.text('Tap on for accuracy (0)'), findsOneWidget);
      final first = out.last;
      await tap(tester, key('tap-in-2-menu'));
      await tap(tester, find.text('Move down'));
      expect(identical(out.last, first), isTrue);
      await tap(tester, key('tuner-tab'));
      final restored = MetronomeController();
      addTearDown(restored.dispose);
      await restored.load();
      expect(restored.failure, isNull);
      expect(restored.playing, isFalse);
      final panels = restored.panels.whereType<TapInPanel>();
      expect(panels.map((p) => p.effect.taps), [3, 1]);
      expect(panels.map((p) => p.effect.autoStart), [false, true]);
      restored.addStop(cycles: 2);
      expect(restored.panels.last.storageKey, 'stop-3');
      await restored.flush();
    },
  );

  Playhead reading(int tenths, int bars, int beats) => Playhead(
    column: 0,
    beat: beats - 1,
    fraction: 0,
    bpm: 100,
    reading: (tenths: tenths, bars: bars, beats: beats),
  );

  testWidgets(
    'Tap-in disarms on background and shares neither taps nor starts with the speed wheel',
    (tester) async {
      final out = _Output();
      final c = await enter(tester, out);
      const note = RhythmNote();
      c.finishEdit(
        Rhythm([
          [note, note],
          [note],
        ]),
      );
      c.addTapIn();
      c.editTapIn(c.panels.last as TapInPanel, autoStart: true, taps: 2);
      c.addStopwatch();
      await tester.pumpAndSettle();
      expect(find.byType(NoteStaff), findsNWidgets(2));
      await press(tester, 'tap-tempo', 1000);
      await press(tester, 'tap-tempo', 1400);
      expect(c.tempo.bpm, 150);
      expect(out.prepared, isFalse);
      expect(out.starts, 0);
      await tester.ensureVisible(key('tap-in-1'));
      await tester.pumpAndSettle();
      await press(tester, 'tap-in-1', 1800);
      expect(out.prepared, isTrue);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      expect(out.prepared, isFalse);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      await press(tester, 'tap-in-1', 2200);
      expect(out.starts, 0);
      await press(tester, 'tap-in-1', 2700);
      expect(out.starts, 1);
      expect(out.last!.rhythm.length, 120);
      expect(out.last!.tempo.bpm, 120);
      out.report(reading(10, 1, 3));
      await tester.pump();
      expect(tester.widget<Text>(key('stopwatch-2-seconds')).data, '1');
      await tap(tester, key('tuner-tab'));
    },
  );

  testWidgets(
    'Stopwatch choices and interval follow the reference and scale with text',
    (tester) async {
      final c = await enter(tester, _Output());
      await tap(tester, key('add-effect'));
      await tap(tester, key('add-stopwatch'));
      final row = tester.getRect(key('stopwatch-time'));
      expect(row.height, 40);
      expect(tester.getTopLeft(find.text('Take time')).dx, row.left + 40);
      final period = tester.getRect(key('stopwatch-period'));
      expect(period.left, row.left + 8);
      expect(period.right, row.right - 8);
      expect(period.top, row.bottom + 8);
      expect(tester.getSize(key('stopwatch-bars')).height, 40);
      expect(tester.getSize(key('stopwatch-beats')).height, 40);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      tester.view.physicalSize = const Size(320, 568);
      await tester.pumpAndSettle();
      await tap(tester, key('stopwatch-bars'));
      await tap(tester, key('stopwatch-beats'));
      await tap(tester, key('stopwatch-confirm'));
      final effect = c.panels.whereType<StopwatchPanel>().single.effect;
      expect(effect.countTime && effect.countBars && effect.countBeats, isTrue);
    },
  );

  testWidgets(
    'Adding a stopwatch keeps the draft through rotation and allocates only on confirm',
    (tester) async {
      final c = await enter(tester, _Output());
      final watches = c.panels.whereType<StopwatchPanel>();
      Future<void> open() async {
        await tap(tester, key('add-effect'));
        await tap(tester, key('add-stopwatch'));
        expect(key('stopwatch-confirm'), findsOneWidget);
        expect(find.text('Time interval: 1.0 s'), findsOneWidget);
      }

      await open();
      await tap(tester, key('stopwatch-time'));
      await tap(tester, key('stopwatch-bars'));
      await tap(tester, find.text('Cancel'));
      expect(watches, isEmpty);

      await open();
      await tester.tapAt(
        tester.getRect(key('stopwatch-period')).centerLeft + const Offset(1, 0),
      );
      await tester.pumpAndSettle();
      await tap(tester, key('stopwatch-beats'));
      tester.view.physicalSize = const Size(844, 390);
      await tester.pumpAndSettle();
      expect(watches, isEmpty);
      expect(find.text('Time interval: 0.1 s'), findsOneWidget);
      var changes = 0;
      void changed() => changes++;
      c.addListener(changed);
      await tap(tester, key('stopwatch-confirm'));
      c.removeListener(changed);
      expect(changes, 1);
      final first = watches.single.effect;
      expect(first.id, 1);
      expect(first.periodMillis, 100);
      expect(first.countTime, isTrue);
      expect(first.countBars, isFalse);
      expect(first.countBeats, isTrue);

      await open();
      await tap(tester, key('stopwatch-time'));
      await tap(tester, key('stopwatch-bars'));
      await tap(tester, key('stopwatch-confirm'));
      expect(watches, hasLength(2));
      expect(watches.first.effect, same(first));
      final second = watches.last.effect;
      expect(second.id, 2);
      expect(second.periodMillis, 1000);
      expect(second.countTime, isFalse);
      expect(second.countBars, isTrue);
      expect(second.countBeats, isFalse);
      await tap(tester, key('tuner-tab'));
    },
  );

  testWidgets(
    'Stopwatch settings preview all counts and commit only on confirmation',
    (tester) async {
      final out = _Output();
      final c = await enter(tester, out);
      await tap(tester, key('metro-play'));
      final score = out.last;
      await tap(tester, key('add-effect'));
      await tap(tester, key('add-stopwatch'));
      await tap(tester, key('stopwatch-confirm'));
      final panel = c.panels.last as StopwatchPanel;
      final card = key('stopwatch-1');
      final slider = key('stopwatch-period');
      String value(String name) =>
          tester.widget<Text>(key('stopwatch-1-$name')).data!;
      expect(value('seconds'), '0');
      expect(key('stopwatch-1-bars'), findsNothing);
      expect(key('stopwatch-1-beats'), findsNothing);
      await tap(tester, card);
      expect(tester.widget<Slider>(slider).divisions, 9);
      expect(find.text('Time interval: 1.0 s'), findsOneWidget);
      await tap(tester, key('stopwatch-time'));
      expect(slider, findsNothing);
      await tap(tester, key('stopwatch-bars'));
      await tap(tester, find.text('Cancel'));
      expect(panel.effect.countTime, isTrue);
      expect(panel.effect.countBars, isFalse);
      await tap(tester, card);
      await tester.tapAt(
        tester.getRect(slider).centerLeft + const Offset(1, 0),
      );
      await tester.pumpAndSettle();
      expect(find.text('Time interval: 0.1 s'), findsOneWidget);
      await tap(tester, key('stopwatch-bars'));
      await tap(tester, key('stopwatch-beats'));
      await tap(tester, key('stopwatch-confirm'));
      expect(panel.effect.periodMillis, 100);
      out.report(reading(37, 2, 5));
      await tester.pump();
      expect(value('seconds'), '3.7');
      expect(value('bars'), '2');
      expect(value('beats'), '5');
      await tester.pump(const Duration(seconds: 5));
      expect(value('seconds'), '3.7');
      await tap(tester, key('stopwatch-1-switch'));
      expect(key('stopwatch-1-seconds'), findsNothing);
      out.report(reading(52, 3, 7));
      await tap(tester, key('stopwatch-1-switch'));
      expect(value('seconds'), '5.2');
      expect(value('beats'), '7');
      expect(identical(out.last, score), isTrue);
      await out.stop();
      await tester.pumpAndSettle();
      expect(c.playing, isFalse);
      expect(c.position.value, isNull);
      expect(value('seconds'), '5.2');
      c.audition(const RhythmNote());
      await tester.pumpAndSettle();
      expect(value('beats'), '7');
      await tap(tester, key('metro-play'));
      await tester.ensureVisible(card);
      await tester.pumpAndSettle();
      expect(value('seconds'), '0.0');
      expect(value('beats'), '0');
      expect(value('bars'), '0');
      await tap(tester, key('tuner-tab'));
    },
  );

  testWidgets(
    'Collapsed stopwatch prioritizes seconds and falls back to beats',
    (tester) async {
      final out = _Output();
      final c = await enter(tester, out, size: const Size(320, 568));
      c.addStopwatch();
      c.editStopwatch(
        c.panels.last as StopwatchPanel,
        countBeats: true,
        countBars: true,
        periodMillis: 300,
      );
      c.togglePlay();
      await tester.pumpAndSettle();
      // Drag beside the speed wheel, which handles vertical gestures itself.
      await tester.dragFrom(const Offset(12, 422), const Offset(0, -360));
      await tester.pumpAndSettle();
      out.report(reading(1234567, 12345, 123456));
      await tester.pumpAndSettle();
      expect(find.text('123456.6'), findsOneWidget);
      await tap(tester, key('stopwatch-1-menu'));
      await tap(tester, find.text('Minimize'));
      expect(find.text('123456.6 s'), findsOneWidget);
      expect(find.text('123456'), findsNothing);
      await tap(tester, key('stopwatch-1'));
      await tap(tester, key('stopwatch-time'));
      await tap(tester, key('stopwatch-confirm'));
      expect(find.text('123456'), findsOneWidget);
      expect(find.text('123456.6 s'), findsNothing);
      await tap(tester, key('stopwatch-1-switch'));
      expect(find.text('123456'), findsNothing);
      await tap(tester, key('stopwatch-1-switch'));
      await tap(tester, key('stopwatch-1-menu'));
      await tap(tester, find.text('Maximize'));
      expect(find.text('12345'), findsOneWidget);
      expect(find.text('123456'), findsOneWidget);
      await tap(tester, key('stopwatch-1-menu'));
      await tap(tester, find.text('Delete'));
      expect(c.panels.whereType<StopwatchPanel>(), isEmpty);
      expect(out.running, isTrue);
      await tap(tester, key('tuner-tab'));
    },
  );

  testWidgets(
    'Multiple stopwatches restore distinct settings but no playback history',
    (tester) async {
      final out = _Output();
      final c = await enter(tester, out, size: const Size(740, 360));
      c.addTapIn();
      c.addStopwatch();
      c.addStop(cycles: 3);
      c.addStopwatch();
      final watches = c.panels.whereType<StopwatchPanel>();
      c.editStopwatch(watches.first, periodMillis: 200, countBeats: true);
      c.editStopwatch(watches.last, countTime: false, countBars: true);
      c.togglePlay();
      out.report(reading(27, 1, 4));
      await tester.pumpAndSettle();
      expect(find.text('2.6'), findsOneWidget);
      await tap(tester, key('stopwatch-4-menu'));
      await tap(tester, find.text('Move up'));
      await tap(tester, key('stopwatch-4-menu'));
      await tap(tester, find.text('Minimize'));
      await tap(tester, key('stopwatch-4-switch'));
      await tap(tester, key('tuner-tab'));
      expect(c.reading.value.beats, 4);
      final restored = MetronomeController();
      addTearDown(restored.dispose);
      await restored.load();
      expect(restored.failure, isNull);
      expect(restored.reading.value, (tenths: 0, bars: 0, beats: 0));
      expect(restored.panels.map((p) => p.storageKey), [
        'play',
        'speed',
        'rhythm',
        'tap-in-1',
        'stopwatch-2',
        'stopwatch-4',
        'stop-3',
      ]);
      final saved = restored.panels.whereType<StopwatchPanel>();
      expect(
        saved.map((p) => p.effect.toJson()),
        watches.map((p) => p.effect.toJson()),
      );
      expect(restored.collapsed.single, saved.last);
      expect(saved.last.effect.enabled, isFalse);
    },
  );

  testWidgets(
    'Stopwatch permits hiding every indicator and restoring only bars',
    (tester) async {
      final c = await enter(tester, _Output(), size: const Size(720, 360));
      await tap(tester, key('add-effect'));
      await tap(tester, key('add-stopwatch'));
      await tap(tester, key('stopwatch-confirm'));
      await tap(tester, key('stopwatch-1'));
      await tap(tester, key('stopwatch-time'));
      await tap(tester, key('stopwatch-confirm'));
      expect(key('stopwatch-1-seconds'), findsNothing);
      expect(key('stopwatch-1-bars'), findsNothing);
      expect(key('stopwatch-1-beats'), findsNothing);
      expect((c.panels.last as StopwatchPanel).effect.enabled, isTrue);
      await tap(tester, key('stopwatch-1'));
      await tap(tester, key('stopwatch-bars'));
      await tap(tester, key('stopwatch-confirm'));
      expect(key('stopwatch-1-bars'), findsOneWidget);
      await tap(tester, key('tuner-tab'));
    },
  );

  testWidgets(
    'Stop playback focuses a validated cycle count and only commits on confirmation',
    (tester) async {
      final c = await enter(tester, _Output());
      await tap(tester, key('add-effect'));
      await tap(tester, key('add-stop-playback'));
      final field = key('stop-cycle');
      final confirm = key('stop-confirm');
      expect(tester.widget<TextField>(field).controller!.text, '16');
      expect(tester.testTextInput.isVisible, isTrue);
      expect(find.text('Cycles until stop'), findsOneWidget);
      await tap(tester, find.byTooltip('Delete'));
      expect(find.text('Must be a valid number'), findsOneWidget);
      for (final value in ['0', '-1', '2147483648', '2.5', '0x10']) {
        await tester.enterText(field, value);
        await tester.pump();
        expect(tester.widget<TextButton>(confirm).onPressed, isNull);
      }
      await tester.enterText(field, '2');
      await tap(tester, find.text('Cancel'));
      expect(c.stops, isEmpty);
      await tap(tester, key('add-effect'));
      await tap(tester, key('add-stop-playback'));
      await tap(tester, confirm);
      expect(c.stops.single.cycles, 16);
      expect(c.stops.single.enabled, isTrue);
      expect(find.text('Cycles until stop: 16'), findsOneWidget);
      await tap(tester, key('stop-1'));
      await tester.enterText(field, '7');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(c.stops.single.cycles, 16);
      await tap(tester, key('tuner-tab'));
    },
  );

  testWidgets(
    'Stop playback edits, disables, collapses and deletes during live playback',
    (tester) async {
      final output = _Output();
      final c = await enter(tester, output);
      await tap(tester, key('metro-play'));
      await tap(tester, key('add-effect'));
      await tap(tester, key('add-stop-playback'));
      await tester.enterText(key('stop-cycle'), '3');
      await tap(tester, key('stop-confirm'));
      expect(output.last!.stops.single.cycles, 3);
      final badge = key('stop-1-countdown');
      Future<void> report(int left) async {
        output.report(
          Playhead(
            bpm: 100,
            beat: 3 - left,
            fraction: 0,
            column: 0,
            stopCountdowns: {1: left},
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.descendant(of: badge, matching: find.text('$left')),
          findsOneWidget,
        );
      }

      await report(3);
      await tap(tester, key('stop-1-menu'));
      await tap(tester, find.text('Minimize'));
      expect(find.text('Stop playback'), findsOneWidget);
      expect(find.text('Cycles until stop: 3'), findsNothing);
      await report(2);
      await tap(tester, key('stop-1-switch'));
      expect(badge, findsNothing);
      expect(output.last!.stops.single.enabled, isFalse);
      await tap(tester, key('stop-1'));
      await tester.enterText(key('stop-cycle'), '1');
      await tap(tester, key('stop-confirm'));
      expect(output.last!.stops.single.cycles, 1);
      expect(output.last!.stops.single.enabled, isFalse);
      await tap(tester, key('stop-1-switch'));
      await report(1);
      await report(0);
      await output.stop();
      await tester.pumpAndSettle();
      expect(c.playing, isFalse);
      expect(c.position.value, isNull);
      expect(badge, findsNothing);
      await tap(tester, key('metro-play'));
      await tap(tester, key('stop-1-menu'));
      await tap(tester, find.text('Delete'));
      expect(output.last!.stops, isEmpty);
      expect(c.collapsed, isEmpty);
      expect(output.running, isTrue);
      await tap(tester, key('tuner-tab'));
    },
  );

  testWidgets(
    'Stop playback panels restore across mixed effects and share unique identifiers',
    (tester) async {
      final c = await enter(tester, _Output(), size: const Size(740, 360));
      c.addMute(percent: 30, startCycle: 5);
      c.addSpeed(delta: -3, every: 1, limit: 80, stopAtLimit: false);
      c.addVolume();
      await tester.pumpAndSettle();
      for (final cycles in ['2', '5']) {
        await tap(tester, key('add-effect'));
        await tap(tester, key('add-stop-playback'));
        await tester.enterText(key('stop-cycle'), cycles);
        await tap(tester, key('stop-confirm'));
      }
      await tap(tester, key('stop-5-menu'));
      await tap(tester, find.text('Move up'));
      await tap(tester, key('stop-5-switch'));
      await tap(tester, key('stop-5-menu'));
      await tap(tester, find.text('Minimize'));
      await tap(tester, key('tuner-tab'));
      final restored = MetronomeController();
      await restored.load();
      expect(restored.failure, isNull);
      expect(restored.playing, isFalse);
      expect(restored.panels.map((p) => p.storageKey), [
        'play',
        'speed',
        'rhythm',
        'mute-1',
        'speed-effect-2',
        'volume-3',
        'stop-5',
        'stop-4',
      ]);
      expect(restored.stops.map((s) => s.enabled), [false, true]);
      expect(restored.stops.map((s) => s.cycles), [5, 2]);
      expect(restored.collapsed.single.storageKey, 'stop-5');
      restored.addVolume();
      expect(restored.volumes.last.id, 6);
      await restored.flush();
      restored.dispose();
    },
  );

  testWidgets('Stop playback fits a ten-digit countdown on narrow screens', (
    tester,
  ) async {
    final output = _Output();
    final c = await enter(tester, output, size: const Size(320, 568));
    await tap(tester, key('metro-play'));
    await tap(tester, key('add-effect'));
    await tap(tester, key('add-stop-playback'));
    await tester.enterText(key('stop-cycle'), '2147483647');
    await tap(tester, key('stop-confirm'));
    expect(c.stops.single.cycles, 2147483647);
    output.report(
      const Playhead(
        bpm: 100,
        beat: 0,
        fraction: 0,
        column: 0,
        stopCountdowns: {1: 2147483647},
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(key('stop-1'));
    await tester.pumpAndSettle();
    final badge = tester.getRect(find.text('2147483647'));
    expect(badge.right, lessThan(tester.getRect(key('stop-1-menu')).left));
    expect(badge.top, greaterThanOrEqualTo(tester.getRect(key('stop-1')).top));
    await tap(tester, key('tuner-tab'));
  });

  testWidgets('Stop playback remains usable with a landscape keyboard', (
    tester,
  ) async {
    final c = await enter(tester, _Output(), size: const Size(640, 320));
    await tap(tester, key('add-effect'));
    await tap(tester, key('add-stop-playback'));
    tester.view.viewInsets = const FakeViewPadding(bottom: 180);
    addTearDown(tester.view.resetViewInsets);
    final field = key('stop-cycle');
    await tester.enterText(field, '12');
    await tester.pumpAndSettle();
    await tester.ensureVisible(field);
    await tester.pumpAndSettle();
    expect(field.hitTestable(), findsOneWidget);
    expect(key('stop-confirm').hitTestable(), findsOneWidget);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    expect(c.stops.single.cycles, 12);
    await tap(tester, key('tuner-tab'));
  });

  testWidgets(
    'Random mute dialog validates cycle and previews probability without applying drafts',
    (tester) async {
      final output = _Output();
      final c = await enter(tester, output);
      await tap(tester, key('add-effect'));
      await tap(tester, find.text('Cancel'));
      expect(c.mutes, isEmpty);
      await tap(tester, key('add-effect'));
      await tap(tester, key('add-random-mute'));
      final slider = key('mute-probability');
      expect(tester.widget<Slider>(slider).divisions, 20);
      expect(find.text('Probability to be muted: 50 %'), findsOneWidget);
      expect(tester.widget<TextField>(key('mute-cycle')).controller!.text, '1');
      await tap(tester, find.byTooltip('Delete'));
      expect(find.text('Must be a valid number'), findsOneWidget);
      for (final invalid in ['0', '-1', '1.5', '2147483648']) {
        await tester.enterText(key('mute-cycle'), invalid);
        await tester.pump();
        expect(
          tester.widget<TextButton>(key('mute-confirm')).onPressed,
          isNull,
        );
      }
      await tester.enterText(key('mute-cycle'), '3');
      await tester.pumpAndSettle();
      final track = tester.getRect(slider);
      await tester.tapAt(track.centerLeft + const Offset(2, 0));
      await tester.pumpAndSettle();
      expect(find.text('Notes never muted'), findsOneWidget);
      await tester.tapAt(track.centerRight - const Offset(2, 0));
      await tester.pumpAndSettle();
      expect(find.text('Notes always muted'), findsOneWidget);
      expect(c.mutes, isEmpty);
      await tap(tester, key('mute-confirm'));
      expect(c.mutes.single.startCycle, 3);
      expect(c.mutes.single.percent, 100);
      expect(c.mutes.single.enabled, isTrue);
      await tap(tester, key('mute-1'));
      await tester.enterText(key('mute-cycle'), '5');
      await tap(tester, find.text('Cancel'));
      expect(c.mutes.single.startCycle, 3);
      await tap(tester, key('metro-play'));
      expect(output.last!.mutes.single.percent, 100);
      c.position.value = Playhead(
        bpm: c.tempo.bpm,
        beat: 0,
        column: 0,
        fraction: 0.0,
        muteCountdowns: {1: 2},
      );
      await tester.pump();
      expect(
        find.descendant(of: key('mute-1-countdown'), matching: find.text('2')),
        findsOneWidget,
      );
      c.position.value = Playhead(
        bpm: c.tempo.bpm,
        beat: 2,
        column: 0,
        fraction: 0.0,
        muteCountdowns: {1: 0},
      );
      await tester.pump();
      expect(tester.widget<Badge>(key('mute-1-countdown')).label, isNull);
      await tap(tester, key('mute-1-switch'));
      expect(output.last!.mutes.single.enabled, isFalse);
      expect(key('mute-1-countdown'), findsNothing);
      await tap(tester, key('mute-1'));
      await tester.enterText(key('mute-cycle'), '2');
      await tap(tester, key('mute-confirm'));
      expect(output.last!.mutes.single.startCycle, 2);
      expect(output.last!.mutes.single.enabled, isFalse);
      await tap(tester, key('mute-1-switch'));
      expect(output.last!.mutes.single.enabled, isTrue);
      await tap(tester, key('mute-1-menu'));
      await tap(tester, find.text('Delete'));
      expect(output.last!.mutes, isEmpty);
      expect(output.running, isTrue);
      await tap(tester, key('tuner-tab'));
    },
  );

  testWidgets(
    'Maximum countdown stays clear of the menu on a narrow collapsed card',
    (tester) async {
      final c = await enter(tester, _Output(), size: const Size(320, 568));
      await tap(tester, key('add-effect'));
      await tap(tester, key('add-random-mute'));
      await tester.enterText(key('mute-cycle'), '2147483647');
      await tester.pumpAndSettle();
      await tap(tester, key('mute-confirm'));
      expect(c.mutes.single.startCycle, 2147483647);
      await tap(tester, key('mute-1-menu'));
      await tap(tester, find.text('Minimize'));
      await tester.drag(find.byType(ListView), const Offset(0, 350));
      await tester.pumpAndSettle();
      await tap(tester, key('metro-play'));
      c.position.value = Playhead(
        bpm: c.tempo.bpm,
        beat: 0,
        column: 0,
        fraction: 0.0,
        muteCountdowns: {1: 2147483646},
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(key('mute-1'));
      await tester.pumpAndSettle();
      final digits = tester.getRect(find.text('2147483646'));
      expect(digits.right, lessThan(tester.getRect(key('mute-1-menu')).left));
      expect(
        digits.top,
        greaterThanOrEqualTo(tester.getRect(key('mute-1')).top),
      );
      await tap(tester, key('tuner-tab'));
    },
  );

  testWidgets(
    'Landscape numeric keyboard leaves the cycle field and submit usable',
    (tester) async {
      final c = await enter(tester, _Output(), size: const Size(640, 320));
      await tap(tester, key('add-effect'));
      await tap(tester, key('add-random-mute'));
      final field = key('mute-cycle');
      await tap(tester, field);
      tester.view.viewInsets = const FakeViewPadding(bottom: 180);
      addTearDown(tester.view.resetViewInsets);
      await tester.enterText(field, '17');
      await tester.pumpAndSettle();
      await tester.ensureVisible(field);
      await tester.pumpAndSettle();
      expect(field.hitTestable(), findsOneWidget);
      expect(key('mute-confirm').hitTestable(), findsOneWidget);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      expect(c.mutes.single.startCycle, 17);
      await tap(tester, key('tuner-tab'));
    },
  );

  testWidgets(
    'Landscape supports multiple mutes with independent layout and persistence',
    (tester) async {
      final c = await enter(tester, _Output(), size: const Size(740, 360));
      for (var i = 0; i < 2; i++) {
        await tap(tester, key('add-effect'));
        await tap(tester, key('add-random-mute'));
        await tap(tester, key('mute-confirm'));
      }
      await tap(tester, key('mute-2-switch'));
      await tap(tester, key('mute-2-menu'));
      await tap(tester, find.text('Move up'));
      expect(c.mutes.map((m) => m.id), [2, 1]);
      await tap(tester, key('mute-2-menu'));
      await tap(tester, find.text('Minimize'));
      expect(find.text('Random mute, 50 %'), findsOneWidget);
      await tap(tester, key('mute-2-menu'));
      await tap(tester, find.text('Move up'));
      await tap(tester, key('tuner-tab'));
      final restored = MetronomeController();
      await restored.load();
      expect(restored.failure, isNull);
      expect(restored.panels.map((p) => p.storageKey), [
        'play',
        'speed',
        'mute-2',
        'rhythm',
        'mute-1',
      ]);
      expect(restored.collapsed.single, restored.panels[2]);
      expect(restored.mutes.map((m) => m.enabled), [false, true]);
      restored.addMute(percent: 75, startCycle: 5);
      expect(restored.mutes.map((m) => m.id), [2, 1, 3]);
      await restored.flush();
      restored.dispose();
    },
  );

  testWidgets(
    'Version one preferences survive adding the first effect on a small display',
    (tester) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        MetronomeController.preferencesKey,
        jsonEncode({
          'lines': Rhythm([
            [const RhythmNote(sound: Drum.claves, volume: .25)],
          ]).lines,
          'panels': ['rhythm', 'speed', 'play'],
          'collapsed': ['speed'],
          'min': 20,
          'max': 400,
          'step': 1,
          'bpm': 136,
          'beat': 'eighth',
          'sensitivity': 4,
          'style': 'bounce',
        }),
      );
      final c = await enter(tester, _Output(), size: const Size(320, 568));
      expect(c.failure, isNull);
      expect(c.mutes, isEmpty);
      await tap(tester, key('add-effect'));
      await tap(tester, key('add-random-mute'));
      await tap(tester, key('mute-confirm'));
      await tap(tester, key('tuner-tab'));
      final restored = MetronomeController();
      await restored.load();
      expect(restored.mutes.single.percent, 50);
      expect(restored.tempo.bpm, 136);
      expect(restored.tempo.beat, NoteValue.eighth);
      expect(restored.collapsed.single, MetroPanel.speed);
      expect(restored.rhythm.lines.single.single.sound, Drum.claves);
      expect(restored.rhythm.lines.single.single.volume, .25);
      restored.dispose();
    },
  );

  testWidgets(
    'Landscape menus, wheel, transport failure, retry and background cleanup',
    (tester) async {
      final output = _Output()..fail = true;
      final c = await enter(tester, output, size: const Size(740, 360));
      await tap(tester, key('metro-play'));
      expect(c.playing, isFalse);
      expect(c.failure, MetroFailure.playback);
      output.fail = false;
      await tap(tester, key('metro-play'));
      expect(output.running, isTrue);
      await tap(tester, key('speed-menu'));
      await tap(tester, find.text('Minimize'));
      expect(key('speed-wheel'), findsNothing);
      await tap(tester, key('speed-menu'));
      await tap(tester, find.text('Maximize'));
      await tap(tester, key('speed-menu'));
      await tap(tester, find.text('Speed changing sensitivity'));
      expect(find.text('3 steps per cm'), findsOneWidget);
      await tester.tapAt(
        tester.getRect(find.byType(Slider)).centerLeft + const Offset(1, 0),
      );
      await tester.pumpAndSettle();
      final sensitivity = tester
          .getSemantics(find.byType(Slider))
          .getSemanticsData();
      expect(sensitivity.value, '1 step per cm');
      expect(sensitivity.increasedValue, '2 steps per cm');
      await tester.tapAt(tester.getCenter(find.byType(Slider)));
      await tester.pumpAndSettle();
      await tap(tester, find.text('Confirm'));
      expect(c.sensitivity, greaterThan(3));
      await tester.ensureVisible(key('speed-wheel'));
      final wheel = tester.getRect(key('speed-wheel'));
      await tester.timedDragFrom(
        wheel.centerLeft + const Offset(23, 48),
        const Offset(0, -96),
        const Duration(milliseconds: 450),
      );
      await tester.pumpAndSettle();
      expect(c.tempo.bpm, greaterThan(100));
      await tap(tester, key('rhythm-menu'));
      await tap(tester, find.text('Move up'));
      expect(c.panels[1], MetroPanel.rhythm);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      expect(output.running, isFalse);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(c.playing, isFalse);
    },
  );

  testWidgets(
    'Unlinked scene, toolbar and dialog match the reference phone layout',
    (tester) async {
      await enter(tester, _Output(), size: const Size(412, 915));
      expect(key('scene-menu'), findsNothing);
      expect(tester.getSize(find.byType(AppBar)).height, 64);
      expect(
        tester.getRect(key('scene-save')).right,
        tester.getRect(key('scene-library')).right,
      );
      await tap(tester, key('add-effect'));
      final surface = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byWidgetPredicate(
          (w) => w is Material && w.type == MaterialType.card,
        ),
      );
      expect(tester.getSize(surface).width, 320);
      tester.view.physicalSize = const Size(915, 412);
      await tester.pumpAndSettle();
      expect(tester.getSize(surface).width, 320);
      await tap(tester, key('add-speed-effect'));
      expect(tester.getSize(surface).width, 320);
      await tap(tester, find.text('Cancel'));
      tester.view.physicalSize = const Size(412, 915);
      await tester.pumpAndSettle();
      await tap(tester, key('edit-rhythm'));
      expect(tester.getSize(find.byType(AppBar)).height, 64);
      expect(tester.getSize(find.byType(NoteStaff).first).height, 64);
      await tap(tester, find.text('Save'));
      await tap(tester, key('tuner-tab'));
    },
  );

  testWidgets(
    'Small landscape phones show two usable columns and respect side insets',
    (tester) async {
      final c = await enter(tester, _Output(), size: const Size(568, 320));
      final scene = tester.getRect(key('scene-library'));
      final play = tester.getRect(key('metro-play'));
      expect(play.left, scene.right + 4);
      expect(scene.top, play.top);
      await tap(tester, key('speed-1'));
      expect(c.tempo.bpm, 101);
      await tap(tester, key('bpm'));
      await tap(tester, find.text('Cancel'));
      await tap(tester, key('edit-rhythm'));
      expect(find.byType(RhythmEditor), findsOneWidget);
      await tap(tester, find.byTooltip('Close'));
      addTearDown(tester.view.resetPadding);
      tester.view.padding = const FakeViewPadding(left: 48);
      await tester.pumpAndSettle();
      expect(
        tester.getRect(key('metro-play')).left,
        tester.getRect(key('scene-library')).left,
      );
      await tap(tester, key('speed--1'));
      expect(c.tempo.bpm, 100);
      await tap(tester, key('tuner-tab'));
    },
  );

  testWidgets(
    'Landscape dialogs use the full safe height and keep the third option visible',
    (tester) async {
      tester.view.padding = const FakeViewPadding(top: 24, bottom: 24);
      tester.view.viewPadding = const FakeViewPadding(top: 24, bottom: 24);
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetViewPadding);
      await enter(tester, _Output(), size: const Size(915, 412));
      await tap(tester, key('add-effect'));
      final surface = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byWidgetPredicate(
          (w) => w is Material && w.type == MaterialType.card,
        ),
      );
      expect(tester.getRect(surface), const Rect.fromLTWH(297.5, 24, 320, 364));
      expect(key('add-speed-effect').hitTestable(), findsOneWidget);
      await tester.tap(key('add-speed-effect'));
      await tester.pumpAndSettle();
      expect(key('speed-delta'), findsOneWidget);
      expect(tester.getRect(surface), const Rect.fromLTWH(297.5, 24, 320, 364));
      await tap(tester, find.text('Cancel'));
      await tap(tester, key('edit-rhythm'));
      expect(tester.getTopLeft(find.text('Rhythm')).dx, 56);
      await tap(tester, find.byTooltip('Close'));
      await tap(tester, key('tuner-tab'));
    },
  );

  testWidgets(
    'Large text retains editor and effect actions across narrow and landscape layouts',
    (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final c = await enter(tester, _Output(), size: const Size(320, 568));
      await tap(tester, key('edit-rhythm'));
      await tap(tester, key('eighth'));
      await tap(tester, find.text('Save'));
      expect(c.rhythm.lines.single.single.value, NoteValue.eighth);
      await tap(tester, key('add-effect'));
      await tap(tester, key('add-random-mute'));
      tester.view.physicalSize = const Size(640, 320);
      await tester.pumpAndSettle();
      await tap(tester, find.text('Confirm'));
      expect(c.panels.whereType<MutePanel>(), hasLength(1));
      await tap(tester, key('tuner-tab'));
    },
  );

  testWidgets(
    'Panel headings, actions and menus remain distinct for screen readers',
    (tester) async {
      await enter(tester, _Output());
      expect(find.bySemanticsLabel('Speed'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp(r'^\s*=')), findsNothing);
      expect(tester.getSemantics(key('beat-note')).label, 'Beat note');
      for (final name in ['Play', 'Speed', 'Rhythm']) {
        expect(find.byTooltip('Show menu · $name'), findsOneWidget);
      }
      final anchor = tester.getRect(key('play-menu'));
      await tap(tester, find.byTooltip('Show menu · Play'));
      expect(
        tester.getRect(find.text('Tick visualization')).top,
        greaterThanOrEqualTo(anchor.bottom),
      );
      await tap(tester, find.text('Tick visualization'));
      await tap(tester, find.text('Cancel'));
      final edit = tester.getSemantics(key('edit-rhythm'));
      expect(edit.label, 'Rhythm');
      expect(edit.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
      edit.owner!.performAction(edit.id, SemanticsAction.tap);
      await tester.pumpAndSettle();
      expect(find.byType(RhythmEditor), findsOneWidget);
      expect(find.byTooltip('Show menu · Line 1'), findsOneWidget);
      await tap(tester, find.byTooltip('Close'));
      await tap(tester, key('add-effect'));
      await tap(tester, key('add-volume'));
      expect(find.byTooltip('Show menu · Volume'), findsOneWidget);
      await tap(tester, key('tuner-tab'));
    },
  );

  testWidgets(
    'A screen reader can inspect the beat and move notes without dragging',
    (tester) async {
      final c = await enter(tester, _Output());
      expect(tester.getSemantics(key('beat-note')).value, 'Quarter');
      const first = RhythmNote(sound: Drum.snare, volume: .25);
      const last = RhythmNote(value: NoteValue.eighth, tuplet: Tuplet.triplet);
      c.finishEdit(
        Rhythm([
          [first, last],
        ]),
      );
      await tester.pumpAndSettle();
      await tap(tester, key('edit-rhythm'));
      final note = find.byKey(const ValueKey(first));
      await tester.ensureVisible(note);
      await tester.pumpAndSettle();
      final node = tester.getSemantics(note);
      final data = node.getSemanticsData();
      expect(data.label, contains('Snare'));
      expect(data.value, contains('Quarter'));
      expect(data.value, contains('25 %'));
      expect(data.hasAction(SemanticsAction.longPress), isTrue);
      expect(tester.getSize(note).width, greaterThanOrEqualTo(48));
      final id = data.customSemanticsActionIds!.single;
      expect(CustomSemanticsAction.getAction(id)!.label, 'Move right');
      node.owner!.performAction(node.id, SemanticsAction.customAction, id);
      await tester.pumpAndSettle();
      expect(c.activeRhythm.lines.single, [last, first]);
      final moved = tester.getSemantics(note).getSemanticsData();
      expect(
        CustomSemanticsAction.getAction(
          moved.customSemanticsActionIds!.single,
        )!.label,
        'Move left',
      );
      await tap(tester, find.text('Save'));
      expect(c.rhythm.lines.single, [last, first]);
    },
  );

  testWidgets('Volume announces one value and adjusts selected notes', (
    tester,
  ) async {
    final c = await enter(tester, _Output());
    await tap(tester, key('edit-rhythm'));
    final volume = tester.getSemantics(key('volume'));
    expect(volume.getSemanticsData().label, 'Volume');
    expect(volume.getSemanticsData().value, '100 %');
    expect(volume.getSemanticsData().decreasedValue, '99 %');
    volume.owner!.performAction(volume.id, SemanticsAction.decrease);
    await tester.pumpAndSettle();
    final changed = tester.getSemantics(key('volume')).getSemanticsData();
    expect(changed.label, 'Volume');
    expect(changed.value, '99 %');
    await tap(tester, find.text('Save'));
    expect(c.rhythm.lines.single.single.volume, .99);
  });

  testWidgets(
    'Dragging note volume keeps its value upright beside the handle',
    (tester) async {
      final c = await enter(tester, _Output());
      await tap(tester, key('edit-rhythm'));
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final bubble = key('note-volume-indicator');
      for (final scale in [1.0, 2.0]) {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        await tester.pumpAndSettle();
        final track = tester.getRect(
          find
              .ancestor(of: key('volume'), matching: find.byType(RotatedBox))
              .first,
        );
        expect(bubble, findsNothing);
        final drag = await tester.startGesture(
          track.topCenter + const Offset(0, 2),
        );
        await tester.pump();
        await drag.moveTo(track.center);
        await tester.pumpAndSettle();
        expect(c.activeRhythm.lines.single.single.volume, .5);
        expect(
          find.descendant(of: bubble, matching: find.text('50')),
          findsOneWidget,
        );
        expect(tester.getTopLeft(bubble).dx, track.center.dx + 26);
        expect(tester.getCenter(bubble).dy, track.center.dy);
        expect(
          tester.getSize(bubble).height,
          greaterThanOrEqualTo(24 + 14 * scale),
        );
        expect(
          tester.getSemantics(key('volume')).getSemanticsData().label,
          'Volume',
        );
        await drag.moveTo(track.bottomCenter - const Offset(0, 2));
        await tester.pumpAndSettle();
        expect(
          find.descendant(of: bubble, matching: find.text('0')),
          findsOneWidget,
        );
        expect(tester.getCenter(bubble).dy, track.bottom - 2);
        await drag.up();
        await tester.pumpAndSettle();
        expect(bubble, findsNothing);
      }
    },
  );

  testWidgets(
    'Settings sliders announce the actual signed time and tempo step',
    (tester) async {
      final c = await enter(tester, _Output());
      await tap(tester, key('settings-tab'));
      await tester.scrollUntilVisible(
        key('visual-delay'),
        300,
        scrollable: find.byType(Scrollable).last,
      );
      final delay = tester.getSemantics(key('visual-delay'));
      expect(delay.getSemanticsData().label, 'Delay visual effects');
      expect(
        find.bySemanticsLabel(RegExp('Delay visual effects')),
        findsOneWidget,
      );
      expect(delay.getSemanticsData().value, '0 ms');
      expect(delay.getSemanticsData().decreasedValue, '-1 ms');
      delay.owner!.performAction(delay.id, SemanticsAction.decrease);
      await tester.pumpAndSettle();
      expect(c.feedback.visualMs, -1);
      expect(
        tester.getSemantics(key('visual-delay')).getSemanticsData().value,
        '-1 ms',
      );
      await tester.ensureVisible(key('tempo-step'));
      await tester.pumpAndSettle();
      final step = tester.getSemantics(key('tempo-step'));
      expect(step.getSemanticsData().label, 'Speed increment');
      expect(find.bySemanticsLabel(RegExp('Speed increment')), findsOneWidget);
      expect(step.getSemanticsData().value, '1 bpm');
      expect(step.getSemanticsData().decreasedValue, '0.5 bpm');
      step.owner!.performAction(step.id, SemanticsAction.decrease);
      await tester.pumpAndSettle();
      expect(c.tempo.step, .5);
      await c.flush();
    },
  );

  testWidgets(
    'Media session survives lock, follows the audible tempo and invalidates stale commands',
    (tester) async {
      final transport = MetronomeTransport();
      final channel = transport.channel;
      final messenger = tester.binding.defaultBinaryMessenger;
      final calls = <MethodCall>[];
      var grant = true;
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return call.method == 'begin' ? grant : null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      Future<void> remote(String name, int id) async {
        await messenger.handlePlatformMessage(
          channel.name,
          channel.codec.encodeMethodCall(MethodCall(name, id)),
          (_) {},
        );
        await tester.pump();
      }

      final output = _Output();
      final c = await enter(tester, output, transport: transport);
      c.audition(const RhythmNote());
      await tester.pump();
      expect(calls, isEmpty);
      await tap(tester, key('metro-play'));
      expect(calls.single.method, 'begin');
      expect(calls.single.arguments, {
        'id': 1,
        'play': 'Play',
        'pause': 'Pause',
        'stop': 'Stop playback',
        'title': 'Metronome',
        'bpm': '100 bpm',
      });
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      expect(output.running, isTrue);
      output.report(const Playhead(bpm: 103, beat: 3, column: 0, fraction: 0));
      expect(calls.last.method, 'metadata');
      expect(calls.last.arguments['bpm'], '103 bpm');
      await remote('pause', 1);
      expect(output.running, isFalse);
      expect(c.playing, isFalse);
      await remote('play', 1);
      expect(c.playing, isTrue);
      expect(output.starts, 2);
      expect(output.last!.tempo.bpm, 103);
      await remote('stop', 1);
      expect(output.running, isTrue);
      await remote('stop', 2);
      expect(output.running, isFalse);
      await remote('play', 2);
      expect(output.running, isFalse);
      expect(calls.last.method, 'end');
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      grant = false;
      await tap(tester, key('metro-play'));
      expect(c.failure, MetroFailure.playback);
      expect(output.starts, 2);
      grant = true;
      await tap(tester, key('metro-play'));
      expect(output.starts, 3);
      await tap(tester, key('tuner-tab'));
      await remote('play', 4);
      expect(output.running, isFalse);
      expect(calls.last.method, 'end');
    },
  );

  testWidgets(
    'Feedback controls use device support, persist live offsets and preserve the active scene',
    (tester) async {
      final messenger = tester.binding.defaultBinaryMessenger;
      const channel = MethodChannel('de.moekadu.tuner/metronome');
      messenger.setMockMethodCallHandler(channel, (call) async {
        expect(call.method, 'info');
        return {'vibrator': true, 'queuedMs': 42, 'version': '1.2.3'};
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      final output = _Output();
      final c = await enter(tester, output, size: const Size(320, 568));
      c.saveScene('Practice', c.snapshot());
      await tap(tester, key('metro-play'));
      Navigator.of(tester.element(find.byType(MetronomeScreen))).push<void>(
        MaterialPageRoute(builder: (_) => TempoSettings(controller: c)),
      );
      await tester.pumpAndSettle();
      Slider slider(String id) => tester.widget<Slider>(key(id));
      expect(slider('vibration-delay').onChanged, isNull);
      expect(slider('vibration-strength').onChanged, isNull);
      expect(slider('visual-delay').divisions, 400);
      await tap(tester, key('vibrating-notes'));
      expect(c.feedback.vibrate, isTrue);
      expect(slider('vibration-strength').divisions, 100);
      Future<void> edge(String id, {required bool start}) async {
        final where = key(id);
        await tester.ensureVisible(where);
        await tester.pumpAndSettle();
        final bounds = tester.getRect(where);
        await tester.tapAt(
          start
              ? bounds.centerLeft + const Offset(1, 0)
              : bounds.centerRight - const Offset(1, 0),
        );
        await tester.pumpAndSettle();
      }

      await edge('visual-delay', start: true);
      await edge('vibration-delay', start: false);
      await edge('vibration-strength', start: false);
      expect(c.feedback.visualMs, -200);
      expect(c.feedback.vibrationMs, 200);
      expect(c.feedback.strength, 100);
      expect(c.sceneModified, isFalse);
      expect(output.starts, 1);
      expect(output.running, isTrue);
      await c.flush();
      final restored = MetronomeController(output: _Output());
      addTearDown(restored.dispose);
      await restored.load();
      expect(restored.feedback.toJson(), c.feedback.toJson());
      expect(restored.playing, isFalse);
      await tap(tester, key('metro-about'));
      expect(find.textContaining('1.2.3'), findsOneWidget);
      expect(find.textContaining('AudioTrack'), findsOneWidget);
      expect(find.textContaining('42 ms'), findsOneWidget);
      await tap(tester, find.text('Acknowledged'));
      await tap(tester, key('vibrating-notes'));
      expect(slider('vibration-delay').onChanged, isNull);
      expect(c.feedback.vibrate, isFalse);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tap(tester, key('tuner-tab'));
    },
  );

  testWidgets('All reference languages are selectable and survive a restart', (
    tester,
  ) async {
    final prefs = AppPreferences();
    await tester.pumpWidget(
      ProviderScope(child: TunerApp(initialPreferences: prefs)),
    );
    await tester.pumpAndSettle();
    await tap(tester, key('metronome-tab'));
    final c = tester
        .widget<MetronomeScreen>(find.byType(MetronomeScreen))
        .controller;
    Navigator.of(tester.element(find.byType(MetronomeScreen))).push<void>(
      MaterialPageRoute(builder: (_) => TempoSettings(controller: c)),
    );
    await tester.pumpAndSettle();
    for (final (code, rhythm) in const [
      ('nl', 'Ritme'),
      ('sk', 'Rytmus'),
      ('tr', 'Ritim'),
      ('pt-BR', 'Ritmo'),
    ]) {
      await tap(tester, key('metro-language'));
      final radios = tester.widgetList<RadioListTile<String>>(
        find.byType(RadioListTile<String>),
      );
      const reference = [
        '',
        'en',
        'fr',
        'de',
        'nl',
        'pt-BR',
        'ro',
        'ru',
        'sk',
        'es',
        'tr',
        'uk',
        'zh',
      ];
      final tags = radios.map((r) => r.value);
      expect(tags, containsAll(reference));
      expect(tags.take(reference.length), orderedEquals(reference));
      expect(
        tags,
        unorderedEquals([
          '',
          ...AppLocalizations.supportedLocales.map((l) => l.toLanguageTag()),
        ]),
      );
      expect(
        find.widgetWithText(RadioListTile<String>, 'Português Brasileiro'),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(RadioListTile<String>, 'Nederlands'),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(RadioListTile<String>, 'Slovenčina'),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(RadioListTile<String>, 'Türkçe'),
        findsOneWidget,
      );
      await tap(
        tester,
        find.byWidget(radios.singleWhere((r) => r.value == code)),
      );
      final ctx = tester.element(key('metro-language'));
      expect(Localizations.localeOf(ctx).toLanguageTag(), code);
      expect(AppLocalizations.of(ctx)!.metroRhythm, rhythm);
      final restored = AppPreferences();
      await restored.load();
      expect(restored.language, code);
    }
  });

  testWidgets(
    'Hardware without vibration retains visual calibration and shares host settings with a scoped reset',
    (tester) async {
      final audio = _Output();
      final c = await enter(tester, audio);
      final prefs = c.preferences!;
      prefs.setReferenceFrequency(442);
      c.addStop(cycles: 9);
      c.saveScene('Keep', c.snapshot());
      final custom = c.sounds.save('Stage', SoundBank.sineWaves.sounds);
      c.sounds.select(custom.id);
      c.setTempo(c.tempo.change(step: 2, max: 200));
      c.setFeedback(c.feedback.change(visualMs: -93));
      await c.flush();
      Navigator.of(tester.element(find.byType(MetronomeScreen))).push<void>(
        MaterialPageRoute(builder: (_) => TempoSettings(controller: c)),
      );
      await tester.pumpAndSettle();
      expect(key('visual-delay'), findsOneWidget);
      expect(key('vibrating-notes'), findsNothing);
      await tap(tester, key('metro-appearance'));
      await tap(tester, find.text('Dark'));
      await tap(tester, find.text('Done'));
      expect(prefs.themeMode, ThemeMode.dark);
      await tap(tester, key('metro-language'));
      await tap(tester, find.text('English'));
      expect(prefs.language, 'en');
      await tap(tester, key('metro-awake'));
      expect(prefs.keepScreenOn, isFalse);
      await tap(tester, key('metro-awake'));
      expect(prefs.keepScreenOn, isTrue);
      await tap(tester, key('metro-lock'));
      expect(prefs.displayOnLockScreen, isTrue);
      await tap(tester, key('metro-reset'));
      await tap(tester, find.text('No'));
      expect(c.feedback.visualMs, -93);
      expect(c.sounds.active.id, custom.id);
      await tap(tester, key('metro-reset'));
      await tap(tester, key('confirm-metro-reset'));
      await c.flush();
      expect(c.feedback.visualMs, 0);
      expect(c.tempo.step, 1);
      expect(c.tempo.max, 400);
      expect(c.sounds.active.id, SoundBank.percussion.id);
      expect(c.sounds.custom.single.name, 'Stage');
      expect(c.activeScene!.title, 'Keep');
      expect(c.stops.single.cycles, 9);
      expect(prefs.language, 'en');
      expect(prefs.themeMode, ThemeMode.system);
      expect(prefs.keepScreenOn, isFalse);
      expect(prefs.displayOnLockScreen, isFalse);
      expect(prefs.referenceFrequency, 442);
      final reloaded = AppPreferences();
      await reloaded.load();
      expect(reloaded.language, 'en');
      expect(reloaded.keepScreenOn, isFalse);
      expect(reloaded.referenceFrequency, 442);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tap(tester, key('tuner-tab'));
    },
  );
}
