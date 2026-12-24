import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tuner_flutter/audio/metronome_mixer.dart';
import 'package:tuner_flutter/audio/metronome_player.dart';
import 'package:tuner_flutter/data/sound_files.dart';
import 'package:tuner_flutter/domain/metronome/rhythm.dart';
import 'package:tuner_flutter/domain/metronome/sound_bank.dart';
import 'package:tuner_flutter/l10n/app_localizations.dart';
import 'package:tuner_flutter/state/metronome_controller.dart';
import 'package:tuner_flutter/ui/metronome/metro_icon.dart';
import 'package:tuner_flutter/ui/metronome/metronome_screen.dart';
import 'package:tuner_flutter/ui/metronome/sound_bank_editor.dart';

class _Files extends SoundFiles {
  PickedSound? picked = (
    name: 'rim.wav',
    uri: Uri.parse('content://test/clip'),
  );
  final data = <String, Float32List>{};
  bool fail = false;
  bool shortened = false;
  Completer<void>? delayed;
  int created = 0;
  @override
  Future<PickedSound?> pick() async => picked;
  @override
  Future<ImportedSound> importFile(Uri uri) async {
    await delayed?.future;
    if (fail) throw const FormatException('Bad file');
    final file = 'sample-123-${++created}.wav';
    data[file] = Float32List.fromList([.25, -.125]);
    return (file: file, seconds: shortened ? 5.0 : .125, shortened: shortened);
  }

  @override
  Future<Float32List?> read(String id) async => data[id];
  @override
  Future<void> remove(Set<String> ids) async =>
      data.removeWhere((id, _) => ids.contains(id));
}

class _Output implements MetronomeOutput {
  final applied = <Map<Drum, Float32List>>[];
  final previews = <Float32List>[];
  int starts = 0;
  double gain = 0;
  Completer<void>? done;
  @override
  void setBank(Map<Drum, Float32List> samples) => applied.add(samples);
  @override
  void setVolume(double scaling) => gain = scaling;
  @override
  Future<void> play(
    Score score,
    void Function(Playhead) report, {
    bool once = false,
    Float32List? preview,
  }) async {
    if (preview != null) {
      expect(once, isTrue);
      previews.add(preview);
      return;
    }
    starts++;
    done = Completer<void>();
    return done!.future;
  }

  @override
  void prepare() {}
  @override
  void update(Score score) {}
  @override
  Future<void> stop() async {
    done?.complete();
    done = null;
  }
}

void main() {
  late _Files files;
  late _Output audio;
  late MetronomeController c;
  Finder key(String name) => find.byKey(Key(name), skipOffstage: false);
  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.pumpAndSettle();
    await t.tap(f);
    await t.pumpAndSettle();
  }

  Future<void> press(WidgetTester t, String id) => tap(t, key(id));
  Future<void> choice(WidgetTester t, String slot, String option) async {
    await press(t, 'sound-$slot');
    await press(t, 'sound-option-$option');
  }

  Future<void> start(
    WidgetTester t, {
    Locale locale = const Locale('en'),
    Size size = const Size(390, 844),
    int count = 0,
  }) async {
    SharedPreferences.setMockInitialValues({});
    files = _Files();
    audio = _Output();
    c = MetronomeController(output: audio, soundFiles: files);
    addTearDown(c.dispose);
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    for (var i = 0; i < count; i++) {
      c.sounds.save('Bank $i', SoundBank.sineWaves.sounds);
    }
    await t.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MetronomeScreen(controller: c),
      ),
    );
    await t.pumpAndSettle();
    await tap(
      t,
      find.byTooltip(locale.languageCode == 'zh' ? '设置' : 'Settings'),
    );
    await press(t, 'sound-banks');
  }

  testWidgets(
    'Settings reaches both presets, applies live without restarting, and remains global across scene changes',
    (t) async {
      await start(t);
      expect(find.text('Percussion'), findsOneWidget);
      expect(find.text('Sine waves'), findsOneWidget);
      expect(key('banks-custom'), findsNothing);
      c.saveScene('Test', c.snapshot());
      c.togglePlay();
      await press(t, 'bank--2');
      await c.flush();
      expect(audio.applied.single[Drum.sticks], hasLength(9601));
      expect(audio.applied.single[Drum.rest], isEmpty);
      expect(audio.starts, 1);
      expect(c.playing, isTrue);
      expect(c.sceneModified, isFalse);
      await c.stop();
      c.selectScene(1);
      expect(c.sounds.active.id, -2);
      await press(t, 'banks-back');
      expect(find.text('Sine waves'), findsOneWidget);
      final restored = MetronomeController(output: audio);
      addTearDown(restored.dispose);
      await restored.load();
      expect(restored.sounds.active.id, -2);
      expect(restored.playing, isFalse);
      await c.flush();
    },
  );

  testWidgets('Sound rows keep the staff, slot identity and named actions', (
    t,
  ) async {
    await start(t);
    await press(t, 'bank-new');
    final l = AppLocalizations.of(t.element(find.byType(SoundBankEditor)))!;
    for (final slot in Drum.values) {
      final row = key('sound-${slot.name}');
      Finder icon(String name) => find.descendant(
        of: row,
        matching: find.byWidgetPredicate(
          (w) => w is MetroIcon && w.name == name,
        ),
      );
      final staff = icon('ic_notelines');
      expect(staff, findsOneWidget);
      expect(t.widget<MetroIcon>(staff).fit, BoxFit.fill);
      expect(t.getRect(staff), t.getRect(icon('ic_note2_${slot.glyph}')));
      expect(t.getSize(staff), const Size(56 * 22 / 50, 56));
      expect(t.getSemantics(row).label, slot.label(l));
      expect(
        find.byTooltip('Preview sound · ${slot.label(l)}'),
        findsOneWidget,
      );
      expect(find.byTooltip('Show menu · ${slot.label(l)}'), findsOneWidget);
    }
    await choice(t, 'bass', 'builtIn');
    await press(t, 'record-snare');
    expect(t.getSemantics(key('sound-bass')).label, 'Base, Snare');
    await press(t, 'sound-editor-back');
  });

  testWidgets(
    'Copy opens the seven mappings and editing a copy leaves defaults intact',
    (t) async {
      await start(t);
      await press(t, 'bank--2-copy');
      expect(
        t.widget<TextField>(key('bank-name')).controller!.text,
        'Sine waves (Copy)',
      );
      for (final d in Drum.values) {
        expect(key('sound-${d.name}'), findsOneWidget);
      }
      await press(t, 'bank-clear');
      await t.enterText(key('bank-name'), 'A');
      await choice(t, 'snare', 'builtIn');
      expect(find.byType(RadioListTile<Drum>), findsNWidgets(6));
      await press(t, 'record-claves');
      await choice(t, 'bass', 'mute');
      await choice(t, 'rest', 'sine');
      await t.enterText(key('sound-hz'), '20');
      await t.enterText(key('sound-duration'), '0,25');
      await press(t, 'sound-confirm');
      await press(t, 'sound-rest-preview');
      expect(audio.previews.single, hasLength(12001));
      await press(t, 'bank-save');
      expect(c.sounds.active.id, -1);
      final bank = c.sounds.custom.single;
      expect(bank[Drum.rest].seconds, .25);
      expect(bank[Drum.bass].source, SoundSource.mute);
      expect(bank[Drum.snare].record, Drum.claves);
      expect(SoundBank.sineWaves[Drum.rest].source, SoundSource.mute);
      await press(t, 'bank-1-menu');
      await tap(t, find.text('Copy'));
      await press(t, 'bank-save');
      expect(c.sounds.custom.map((b) => b.name), ['A', 'A (Copy)']);
      await press(t, 'bank-1-menu');
      await tap(t, find.text('Edit'));
      await t.enterText(key('bank-name'), 'discard');
      await press(t, 'sound-editor-back');
      expect(c.sounds.custom.first.name, 'A');
    },
  );

  testWidgets(
    'Sine validation, volume and vibration are committed only on confirm, active edits replace playback samples',
    (t) async {
      await start(t, count: 1);
      await press(t, 'bank-1');
      await press(t, 'bank-1-menu');
      await tap(t, find.text('Edit'));
      await choice(t, 'bass', 'sine');
      bool valid() =>
          t.widget<TextButton>(key('sound-confirm')).onPressed != null;
      for (final hz in ['NaN', '19', '20001', '']) {
        await t.enterText(key('sound-hz'), hz);
        await t.pump();
        expect(valid(), isFalse);
      }
      await t.enterText(key('sound-hz'), '20000');
      for (final duration in ['0', '2.01', 'NaN', '-1']) {
        await t.enterText(key('sound-duration'), duration);
        await t.pump();
        expect(valid(), isFalse);
      }
      await t.enterText(key('sound-duration'), '2');
      await t.pump();
      expect(valid(), isTrue);
      await tap(t, find.text('Cancel'));
      await choice(t, 'bass', 'adjust');
      await press(t, 'sound-volume');
      await t.enterText(key('sound-vibration'), '-1');
      await t.pump();
      expect(valid(), isFalse);
      await t.enterText(key('sound-vibration'), '120');
      await press(t, 'sound-confirm');
      await press(t, 'sound-bass-preview');
      expect(audio.previews.single.length, 4801);
      expect(audio.gain, 1);
      expect(c.sounds.active[Drum.bass].volume, 1);
      await press(t, 'bank-save');
      final updated = c.sounds.active[Drum.bass];
      expect(updated.vibrationMs, 120);
      expect(updated.volume, .5);
      expect(updated.frequency, 440);
      expect(updated.seconds, .1);
      expect(audio.applied.last[Drum.bass], audio.previews.single);
      final restored = MetronomeController(output: audio);
      addTearDown(restored.dispose);
      await restored.load();
      expect(restored.sounds.active[Drum.bass].vibrationMs, 120);
    },
  );

  testWidgets(
    'User files support preview, trim feedback, decode failure and cancel without losing the previous mapping',
    (t) async {
      await start(t);
      await press(t, 'bank-new');
      await t.enterText(key('bank-name'), 'File bank');
      await choice(t, 'bass', 'file');
      expect(find.text('rim.wav'), findsOneWidget);
      expect(find.text('Imported 0.125 s.'), findsOneWidget);
      await press(t, 'sound-bass-preview');
      expect(audio.previews.single, [.25, -.125]);
      files.shortened = true;
      await choice(t, 'bass', 'file');
      expect(find.text('Shortened to 5 s.'), findsOneWidget);
      files.fail = true;
      await choice(t, 'bass', 'file');
      expect(find.text('Loading file failed.'), findsOneWidget);
      files.picked = null;
      await choice(t, 'snare', 'file');
      await press(t, 'bank-save');
      expect(files.data.keys, ['sample-123-2.wav']);
      final bank = c.sounds.custom.single;
      expect(bank[Drum.bass].file, 'sample-123-2.wav');
      expect(bank[Drum.snare].record, Drum.snare);
      files.data.clear();
      await press(t, 'bank-1-menu');
      await tap(t, find.text('Edit'));
      expect(find.text('Loading file failed.'), findsOneWidget);
      await press(t, 'sound-editor-back');
    },
  );

  testWidgets(
    'An import completing after cancel removes its private file and never saves the draft',
    (t) async {
      await start(t);
      await press(t, 'bank-new');
      files.delayed = Completer<void>();
      await press(t, 'sound-bass');
      await t.tap(key('sound-option-file'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
      expect(t.widget<TextButton>(key('bank-save')).onPressed, isNull);
      await t.binding.handlePopRoute();
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
      await t.pumpAndSettle();
      expect(find.byType(SoundBankEditor), findsNothing);
      files.delayed!.complete();
      await t.pumpAndSettle();
      expect(files.created, 1);
      expect(files.data, isEmpty);
      expect(c.sounds.custom, isEmpty);
    },
  );

  testWidgets(
    'Custom sections persist, block moves preserve order, and deleting active entries can be undone',
    (t) async {
      await start(t, count: 4);
      await press(t, 'banks-defaults');
      expect(find.text('Percussion'), findsNothing);
      await press(t, 'bank-2');
      await t.longPress(key('bank-2'));
      await t.pumpAndSettle();
      await press(t, 'bank-3');
      await press(t, 'banks-down');
      expect(c.sounds.custom.map((b) => b.id), [1, 4, 2, 3]);
      await press(t, 'banks-up');
      expect(c.sounds.custom.map((b) => b.id), [1, 2, 3, 4]);
      await press(t, 'banks-menu');
      await tap(t, find.text('Delete items'));
      expect(c.sounds.active.id, -1);
      expect(c.sounds.custom.map((b) => b.id), [1, 4]);
      await tap(t, find.text('Undo'));
      expect(c.sounds.active.id, 2);
      expect(c.sounds.custom.map((b) => b.id), [1, 2, 3, 4]);
      await t.longPress(key('bank-2'));
      await t.pumpAndSettle();
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(key('banks-down'), findsNothing);
      await press(t, 'banks-custom');
      expect(key('bank-2'), findsNothing);
      await c.flush();
      final restored = MetronomeController(output: audio);
      addTearDown(restored.dispose);
      await restored.load();
      expect(restored.sounds.customExpanded, isFalse);
      expect(restored.sounds.defaultsExpanded, isFalse);
      await press(t, 'banks-menu');
      await tap(t, find.text('Delete items'));
      expect(c.sounds.custom, isEmpty);
      expect(find.text('Percussion'), findsOneWidget);
    },
  );

  testWidgets(
    'Only the last deletion releases a copied private file after leaving the library',
    (t) async {
      await start(t);
      await press(t, 'bank-new');
      await t.enterText(key('bank-name'), 'Kit');
      await choice(t, 'snare', 'file');
      await press(t, 'bank-save');
      await press(t, 'bank-1-menu');
      await tap(t, find.text('Copy'));
      await press(t, 'bank-save');
      expect(files.data, hasLength(1));
      await press(t, 'bank-1-menu');
      await tap(t, find.text('Delete'));
      await press(t, 'banks-back');
      expect(files.data, hasLength(1));
      await press(t, 'sound-banks');
      await press(t, 'bank-2-menu');
      await tap(t, find.text('Delete'));
      expect(files.data, hasLength(1));
      await press(t, 'banks-back');
      expect(files.data, isEmpty);
    },
  );

  testWidgets(
    'Volume and vibration inputs are reachable with the landscape keyboard open',
    (t) async {
      await start(t, size: const Size(700, 360));
      await press(t, 'bank-new');
      await choice(t, 'bass', 'adjust');
      t.view.viewInsets = const FakeViewPadding(bottom: 170);
      addTearDown(t.view.resetViewInsets);
      await t.pumpAndSettle();
      await t.ensureVisible(key('sound-vibration'));
      await t.pumpAndSettle();
      await t.enterText(key('sound-vibration'), '177');
      await press(t, 'sound-confirm');
      t.view.resetViewInsets();
      await t.pumpAndSettle();
      await press(t, 'bank-save');
      expect(c.sounds.custom.single[Drum.bass].vibrationMs, 177);
    },
  );

  testWidgets(
    'Chinese settings, note menu and sine dialog work on a narrow device',
    (t) async {
      await start(t, locale: const Locale('zh'), size: const Size(320, 568));
      expect(find.text('打击乐器'), findsOneWidget);
      await press(t, 'bank-new');
      await press(t, 'sound-bass');
      expect(find.text('打开文件'), findsOneWidget);
      expect(find.text('选择内置音色'), findsOneWidget);
      await press(t, 'sound-option-sine');
      expect(find.text('频率'), findsOneWidget);
      await press(t, 'sound-confirm');
      await press(t, 'bank-save');
      expect(c.sounds.custom.single[Drum.bass].frequency, 440);
    },
  );
}
