import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tuner_flutter/audio/audio_file_loader.dart';
import 'package:tuner_flutter/audio/metronome_transport.dart';
import 'package:tuner_flutter/data/sound_files.dart';
import 'package:tuner_flutter/domain/metronome/feedback.dart';
import 'package:tuner_flutter/domain/metronome/rhythm.dart';
import 'package:tuner_flutter/domain/metronome/sound_bank.dart';
import 'package:tuner_flutter/l10n/app_localizations.dart';
import 'package:tuner_flutter/main.dart';
import 'package:tuner_flutter/state/metronome_controller.dart';
import 'package:tuner_flutter/state/tuner_controller.dart';
import 'package:tuner_flutter/ui/metronome/metronome_screen.dart';
import 'package:tuner_flutter/ui/metronome/metronome_settings.dart';
import 'package:tuner_flutter/ui/metronome/rhythm_editor.dart';
import 'package:tuner_flutter/ui/screens/instrument_tuner_screen.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Android PCM playback, live tempo and tuner handoff', (
    tester,
  ) async {
    // Avoid touching user preferences or requesting access to a real microphone.
    // The DSP pipeline and the Android AudioTrack output are both real.
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const ProviderScope(child: TunerApp()));
    await tester.pumpAndSettle();
    final scope = ProviderScope.containerOf(
      tester.element(find.byType(TunerApp)),
      listen: false,
    );
    final tuner = scope.read(tunerControllerProvider.notifier);
    await tuner.startAudioPipeline(forceMock: true);
    expect(scope.read(tunerControllerProvider).isAudioRunning, isTrue);

    Future<void> waitFor(bool Function() condition) async {
      for (var i = 0; i < 60 && !condition(); i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(condition(), isTrue);
    }

    Future<void> tap(String key) async {
      final target = find.byKey(Key(key), skipOffstage: false);
      await tester.ensureVisible(target);
      await tester.pump();
      await tester.tap(target);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    await tap('metronome-tab');
    await waitFor(() => find.byType(MetronomeScreen).evaluate().isNotEmpty);
    await waitFor(() => !scope.read(tunerControllerProvider).isAudioRunning);
    final controller = tester
        .widget<MetronomeScreen>(find.byType(MetronomeScreen))
        .controller;
    controller.finishEdit(
      Rhythm([
        [const RhythmNote(volume: .01)],
      ]),
    );
    await tap('metro-play');
    await waitFor(
      () =>
          (controller.position.value?.beat ?? 0) >= 2 ||
          controller.failure != null,
    );
    expect(controller.failure, isNull);
    expect(controller.playing, isTrue);
    expect(controller.position.value!.beat, greaterThanOrEqualTo(2));
    await tap('add-effect');
    await tap('add-random-mute');
    await tester.enterText(find.byKey(const Key('mute-cycle')), '3');
    await tester.pump();
    await tap('mute-confirm');
    final muteId = controller.mutes.single.id;
    await waitFor(() => controller.position.value?.muteCountdowns[muteId] == 0);
    expect(find.byKey(Key('mute-$muteId-countdown')), findsOneWidget);
    await tap('add-effect');
    await tap('add-volume');
    final volumeId = controller.volumes.single.id;
    expect(controller.volumeScaling, 1);
    await tap('volume-$volumeId-slider');
    expect((controller.volumeScaling * 100).round(), 50);
    expect(controller.position.value!.muteCountdowns[muteId], 0);
    final slider = find.byKey(Key('volume-$volumeId-slider'));
    await tester.tapAt(tester.getRect(slider).centerLeft + const Offset(1, 0));
    await tester.pump();
    expect(controller.volumeScaling, 0);
    final before = controller.position.value!.beat;
    await waitFor(() => (controller.position.value?.beat ?? 0) > before);
    await tap('volume-$volumeId-switch');
    expect(controller.volumeScaling, 1);
    expect(controller.volumes.single.enabled, isFalse);
    expect(controller.failure, isNull);
    expect(controller.position.value!.muteCountdowns[muteId], 0);
    // Both commands can reach the writer during the same AudioTrack write.
    final panel = controller.panels.whereType<MutePanel>().single;
    controller.editMute(panel, enabled: false);
    controller.editMute(panel, enabled: true);
    await waitFor(() => controller.position.value?.muteCountdowns[muteId] == 2);
    await tap('mute-$muteId-switch');
    await waitFor(
      () => controller.position.value?.muteCountdowns.isEmpty == true,
    );
    expect(controller.mutes.single.enabled, isFalse);
    expect(controller.playing, isTrue);
    await tap('speed-1');
    expect(controller.tempo.bpm, 101);
    await tap('edit-rhythm');
    expect(find.byType(RhythmEditor), findsOneWidget);
    await tap('eighth');
    await tap('triplet');
    expect(controller.activeRhythm.length, 20);
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(controller.activeRhythm.length, 60);
    // Watch actual AudioTrack head reports across two changes. The BPM wheel
    // should hold at the first target, then follow a descending edit to stop.
    final heard = <double>{};
    void recordTempo() {
      final head = controller.position.value;
      if (head != null) heard.add(head.bpm);
    }

    controller.position.addListener(recordTempo);
    await tap('add-effect');
    await tap('add-speed-effect');
    await tester.enterText(find.byKey(const Key('speed-delta')), '10');
    await tester.enterText(find.byKey(const Key('speed-limit')), '121');
    await tester.pump();
    await tap('speed-confirm');
    final speedId = controller.speeds.single.id;
    await waitFor(() => controller.tempo.bpm == 121);
    expect(heard, containsAll([101.0, 111.0, 121.0]));
    expect(controller.position.value!.speedStates[speedId], (
      atLimit: true,
      cycles: null,
    ));
    final limitBeat = controller.position.value!.beat;
    await waitFor(() => (controller.position.value?.beat ?? 0) > limitBeat);
    expect(controller.tempo.bpm, 121);
    await tap('speed-effect-$speedId');
    await tester.enterText(find.byKey(const Key('speed-delta')), '-20');
    await tester.enterText(find.byKey(const Key('speed-limit')), '101');
    await tester.pump();
    await tap('speed-stop');
    await tap('speed-confirm');
    await waitFor(() => controller.tempo.bpm == 101);
    await waitFor(() => !controller.playing);
    expect(controller.failure, isNull);
    expect(controller.position.value, isNull);
    controller.position.removeListener(recordTempo);
    await tap('speed-effect-$speedId-switch');
    await tap('add-effect');
    await tap('add-stop-playback');
    await tester.enterText(find.byKey(const Key('stop-cycle')), '3');
    await tester.pump();
    await tap('stop-confirm');
    final stopId = controller.stops.single.id;
    final countdown = <int>[];
    final beats = <int>{};
    void recordStop() {
      final head = controller.position.value;
      if (head == null) return;
      beats.add(head.beat);
      final left = head.stopCountdowns[stopId];
      if (left != null && (countdown.isEmpty || countdown.last != left)) {
        countdown.add(left);
      }
    }

    controller.position.addListener(recordStop);
    await tester.drag(find.byType(ListView), const Offset(0, 600));
    await tester.pumpAndSettle();
    await tap('metro-play');
    await waitFor(() => !controller.playing);
    controller.position.removeListener(recordStop);
    expect(countdown, [3, 2, 1, 0]);
    expect(beats, [0, 1, 2]);
    expect(controller.position.value, isNull);
    expect(controller.failure, isNull);
    await tap('metro-play');
    await waitFor(() => controller.position.value?.stopCountdowns[stopId] == 3);
    await tap('metro-play');
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    await tap('stop-$stopId-switch');
    expect(controller.stops.single.enabled, isFalse);
    await tester.drag(find.byType(ListView), const Offset(0, 600));
    await tester.pumpAndSettle();
    await tap('metro-play');
    await waitFor(() => controller.position.value != null);
    await tap('tuner-tab');
    await waitFor(() => scope.read(tunerControllerProvider).isAudioRunning);
    expect(controller.playing, isFalse);
    expect(controller.position.value, isNull);
    expect(controller.failure, isNull);
    expect(find.byType(InstrumentTunerScreen), findsOneWidget);
    // Interrupt a newly started audio pipeline and a pending audio writer.
    // A stale completion must not stop the next player or restart the mic.
    await tap('metronome-tab');
    await waitFor(() => find.byType(MetronomeScreen).evaluate().isNotEmpty);
    await waitFor(() => !scope.read(tunerControllerProvider).isAudioRunning);
    controller.audition(const RhythmNote(volume: .01));
    controller.togglePlay();
    controller.togglePlay();
    controller.togglePlay();
    await waitFor(() => (controller.position.value?.beat ?? 0) >= 1);
    expect(controller.failure, isNull);
    expect(controller.playing, isTrue);
    await tester.binding.handlePopRoute();
    await waitFor(() => scope.read(tunerControllerProvider).isAudioRunning);
    expect(controller.playing, isFalse);
    expect(controller.position.value, isNull);
    expect(find.byType(InstrumentTunerScreen), findsOneWidget);
    await tuner.suspendForMetronome();
  });

  testWidgets(
    'Tap-in starts a six-effect practice run on the Android audio head',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final c = MetronomeController();
      addTearDown(c.dispose);
      const note = RhythmNote(volume: .01);
      c.finishEdit(
        Rhythm([
          [note, note],
          [note],
        ]),
      );
      c.addMute(percent: 100, startCycle: 3);
      c.addVolume();
      c.editVolume(c.panels.last as VolumePanel, volume: .5);
      c.addSpeed(delta: 30, every: 1, limit: 180, stopAtLimit: false);
      c.addStop(cycles: 3);
      c.addTapIn();
      c.editTapIn(c.panels.last as TapInPanel, autoStart: true, taps: 3);
      c.addStopwatch();
      c.editStopwatch(
        c.panels.last as StopwatchPanel,
        periodMillis: 100,
        countBars: true,
        countBeats: true,
      );
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MetronomeScreen(controller: c),
        ),
      );
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, -800));
      await tester.pumpAndSettle();
      final card = find.byKey(const Key('tap-in-5'));
      Future<void> press(int ms) async {
        final pointer = await tester.createGesture();
        await pointer.down(
          tester.getCenter(card),
          timeStamp: Duration(milliseconds: ms),
        );
        await pointer.up(timeStamp: Duration(milliseconds: ms + 10));
        await tester.pump();
      }

      final heard = <double>{};
      final beats = <int>{};
      final bars = <int>{};
      final muted = <int>{};
      final remaining = <int>{};
      c.position.addListener(() {
        final head = c.position.value;
        if (head == null) return;
        heard.add(head.bpm);
        beats.add(head.reading.beats);
        bars.add(head.reading.bars);
        muted.add(head.muteCountdowns[1]!);
        remaining.add(head.stopCountdowns[4]!);
      });

      // Let one armed writer time out without sending any score.
      await press(1000);
      await press(1500);
      await tester.pump(const Duration(milliseconds: 900));
      expect(c.playing, isFalse);
      expect(heard, isEmpty);
      expect(find.text('Play after 3 taps'), findsOneWidget);
      await press(3000);
      await tester.pump(const Duration(milliseconds: 500));
      await press(3500);
      await tester.pump(const Duration(milliseconds: 500));
      expect(c.playing, isFalse);
      expect(heard, isEmpty);
      await press(4000);
      expect(c.playing, isTrue);
      expect(c.tempo.bpm, 120);
      expect(c.volumeScaling, .5);
      for (var i = 0; i < 100 && c.playing; i++) {
        await tester.pump(const Duration(milliseconds: 60));
      }
      expect(c.failure, isNull);
      expect(c.playing, isFalse);
      expect(c.position.value, isNull);
      expect(heard.toList(), [120, 150, 180]);
      expect(muted.toList(), [2, 1, 0]);
      expect(remaining.toList(), [3, 2, 1, 0]);
      expect(beats.toList(), [1, 2, 3, 4, 5, 6]);
      expect(bars.toList(), [0, 1, 2]);
      // 2 beats at each tempo = 118400 frames, or 24 completed tenths.
      expect(c.reading.value, (tenths: 24, bars: 2, beats: 6));
      String value(String name) =>
          tester.widget<Text>(find.byKey(Key('stopwatch-6-$name'))).data!;
      expect(value('seconds'), '2.4');
      expect(value('beats'), '6');
      expect(value('bars'), '2');
      await tester.pumpWidget(const SizedBox.shrink());
      await c.stop();
      await c.flush();
    },
  );

  testWidgets(
    'Scene controls restart Android playback at the selected score and stop at its limit',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final c = MetronomeController();
      addTearDown(c.dispose);
      c.finishEdit(
        Rhythm([
          [const RhythmNote(volume: .01)],
        ]),
      );
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MetronomeScreen(controller: c),
        ),
      );
      await tester.pumpAndSettle();
      Finder key(String name) => find.byKey(Key(name));
      Future<void> tap(String name) async {
        await tester.tap(key(name));
        await tester.pump();
      }

      Future<void> waitFor(bool Function() ready) async {
        for (var i = 0; i < 100 && !ready(); i++) {
          await tester.pump(const Duration(milliseconds: 60));
        }
        expect(c.failure, isNull);
        expect(ready(), isTrue);
      }

      await tap('scene-save');
      await tester.pumpAndSettle();
      await tester.enterText(key('scene-name'), 'Opening');
      await tap('scene-name-save');
      await tester.pumpAndSettle();
      expect(c.activeScene!.title, 'Opening');
      c.setTempo(c.tempo.change(bpm: 150));
      c.addStop(cycles: 3);
      final stop = c.stops.single.id;
      c.saveScene('Finale', c.snapshot());
      await tester.pumpAndSettle();
      await tap('scene-library');
      await tester.pumpAndSettle();
      await tap('scene-previous');
      await tester.pumpAndSettle();
      expect(c.stops, isEmpty);
      expect(c.playing, isFalse);
      final beats = <int>{};
      final heard = <double>{};
      final remaining = <int>{};
      c.position.addListener(() {
        final head = c.position.value;
        if (head == null) return;
        heard.add(head.bpm);
        beats.add(head.beat);
        final left = head.stopCountdowns[stop];
        if (left != null) remaining.add(left);
      });
      await tap('scene-play');
      await waitFor(() => beats.contains(1));
      expect(heard, {100.0});
      expect(key('scene-position'), findsOneWidget);
      expect(key('scene-ticks'), findsOneWidget);
      beats.clear();
      heard.clear();
      await tap('scene-next');
      expect(c.activeScene!.title, 'Finale');
      expect(c.playing, isTrue);
      await waitFor(() => !c.playing);
      expect(heard, {150.0});
      expect(beats.toList(), [0, 1, 2]);
      expect(remaining.toList(), [3, 2, 1, 0]);
      expect(c.position.value, isNull);
      await tester.pumpAndSettle();
      expect(key('scene-position'), findsNothing);
      await tap('scenes-back');
      await tester.pumpAndSettle();
      expect(find.text('Finale'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await c.stop();
      await c.flush();
    },
  );

  testWidgets(
    'Android audio decoding, private sound files and live bank switching',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final directory = await Directory.systemTemp.createTemp('bank-');
      addTearDown(() => directory.delete(recursive: true));
      final files = SoundFiles(directory: directory);
      final c = MetronomeController(soundFiles: files);
      addTearDown(c.dispose);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MetronomeScreen(controller: c),
        ),
      );
      await tester.pumpAndSettle();
      // Feed the Android media extractor a real bundled 16-bit sample. Once
      // imported, the source can be removed without losing the mapping.
      final asset = await rootBundle.load(Drum.sticks.asset);
      final bytes = Uint8List.sublistView(asset);
      final source = await File(
        '${directory.path}/sticks.wav',
      ).writeAsBytes(bytes);
      final imported = await files.importFile(source.uri);
      await source.delete();
      expect(imported.shortened, isFalse);
      expect(
        await files.read(imported.file),
        AudioFileLoader.decodeWavBytes(bytes).samples,
      );
      final sound = SoundBank.percussion[Drum.bass]
          .imported('sticks.wav', imported.file)
          .adjust(volume: .01, vibrationMs: 96);
      final saved = c.sounds.save('Stage', {
        ...SoundBank.percussion.sounds,
        Drum.woodblock: sound,
      });
      c.sounds.select(saved.id);
      await c.flush();
      expect(c.sounds.missing, isEmpty);
      expect(await c.previewSound(sound), isTrue);
      expect(c.playing, isFalse);
      c.finishEdit(
        Rhythm([
          [const RhythmNote(volume: .01)],
        ]),
      );
      c.togglePlay();
      Future<void> nextBeat(int n) async {
        for (var i = 0; i < 80 && (c.position.value?.beat ?? -1) < n; i++) {
          await tester.pump(const Duration(milliseconds: 60));
        }
        expect(c.failure, isNull);
        expect(c.position.value!.beat, greaterThanOrEqualTo(n));
      }

      await nextBeat(1);
      Navigator.of(tester.element(find.byType(MetronomeScreen))).push<void>(
        MaterialPageRoute(builder: (_) => TempoSettings(controller: c)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));
      await tester.tap(find.byKey(const Key('sound-banks')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));
      final first = c.position.value!.beat;
      final heard = <int>[];
      c.position.addListener(() {
        final head = c.position.value;
        if (head != null) heard.add(head.beat);
      });
      await tester.tap(find.byKey(const Key('bank--2')));
      await tester.pump();
      await c.flush();
      expect(c.sounds.active.id, -2);
      await nextBeat(first + 2);
      await tester.tap(find.byKey(const Key('bank-1')));
      await tester.pump();
      await c.flush();
      expect(c.sounds.active.id, saved.id);
      await nextBeat(first + 3);
      expect(heard, orderedEquals(heard.toList()..sort()));
      expect(heard.first, greaterThanOrEqualTo(first));
      await c.stop();
      await c.flush();
      await tester.pumpWidget(const SizedBox.shrink());
      await files.remove({imported.file});
      final restored = MetronomeController(soundFiles: files);
      addTearDown(restored.dispose);
      await restored.load();
      expect(restored.sounds.active[Drum.woodblock].vibrationMs, 96);
      expect(restored.sounds.missing, {Drum.woodblock});
      expect(restored.failure, isNull);
    },
  );

  testWidgets(
    'Android media focus, feedback offsets, automatic stop and rapid reacquisition',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final c = MetronomeController(transport: MetronomeTransport());
      addTearDown(c.dispose);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MetronomeScreen(controller: c),
        ),
      );
      const channel = MethodChannel('de.moekadu.tuner/metronome');
      final info = await channel.invokeMapMethod<String, dynamic>('info');
      expect(info!['vibrator'], isA<bool>());
      expect(info['queuedMs'], 0);
      expect(info['version'], isNotEmpty);
      c.finishEdit(
        Rhythm([
          [const RhythmNote(volume: .05)],
        ]),
      );
      c.setTempo(const Tempo(bpm: 180));
      c.setFeedback(
        const FeedbackSettings(
          visualMs: 200,
          vibrate: true,
          vibrationMs: -200,
          strength: 100,
        ),
      );
      c.addStop(cycles: 5);
      c.togglePlay();
      await c.background();
      Future<void> until(bool Function() ready) async {
        for (var i = 0; i < 100 && !ready(); i++) {
          await tester.pump(const Duration(milliseconds: 40));
        }
        expect(c.failure, isNull);
        expect(ready(), isTrue);
      }

      await until(() => c.position.value != null);
      expect(c.playing, isTrue);
      expect(
        (await channel.invokeMapMethod<String, dynamic>('info'))!['queuedMs'],
        greaterThan(0),
      );
      c.setFeedback(c.feedback.change(visualMs: -200, vibrationMs: 200));
      await until(() => (c.position.value?.beat ?? 0) >= 2);
      c.setFeedback(c.feedback.change(visualMs: 0, vibrate: false));
      await until(() => !c.playing);
      expect(c.reading.value.beats, 5);
      expect(c.reading.value.tenths, 16);
      expect(
        (await channel.invokeMapMethod<String, dynamic>('info'))!['queuedMs'],
        0,
      );
      c.togglePlay();
      await until(() => c.position.value != null);
      await c.suspend();
      await tester.pump();
      expect(c.playing, isFalse);
      expect(c.position.value, isNull);
      expect(
        (await channel.invokeMapMethod<String, dynamic>('info'))!['queuedMs'],
        0,
      );
      await c.flush();
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'AudioTrack reports the queue at each write and releases it on close',
    (tester) async {
      const channel = MethodChannel('de.moekadu.tuner/metronome');
      const rate = Tempo.sampleRate;
      const frames = 960;
      const blocks = 1500;
      final silence = Float32List(frames);
      Future<int> queue() async =>
          (await channel.invokeMapMethod<String, dynamic>('info'))!['queuedMs']
              as int;

      // Probe the sink with the same block size as the mixer. The Android
      // playback head excludes the downstream speaker and Bluetooth latency.
      await tester.pumpWidget(const SizedBox.shrink());
      expect(await queue(), 0);
      final clock = Stopwatch()..start();
      final samples = <int>[];
      int? firstAdvance;
      var previous = 0;
      await channel.invokeMethod<void>('open', rate);
      try {
        for (var i = 1; i <= blocks; i++) {
          final head = (await channel.invokeMethod<int>('write', silence))!;
          final written = i * frames;
          expect(head, inInclusiveRange(previous, written), reason: 'block $i');
          if (head > 0) firstAdvance ??= clock.elapsedMilliseconds;
          previous = head;
          final depth = (written - head) * 1000 ~/ rate;
          samples.add(depth);
          if (i % 50 == 0 || i == 1) {
            expect(await queue(), depth, reason: 'block $i');
          }
        }
      } finally {
        clock.stop();
        await channel.invokeMethod<void>('close');
      }
      expect(await queue(), 0);
      expect(firstAdvance, isNotNull);
      expect(previous, greaterThan((blocks - 50) * frames));
      samples.sort();
      debugPrint(
        'AudioTrack: $blocks writes, head $previous/${blocks * frames} frames, '
        'elapsed ${clock.elapsedMilliseconds} ms, first advance $firstAdvance ms, '
        'queue in ms (min/median/p95/max) ${samples.first}/'
        '${samples[blocks ~/ 2]}/${samples[blocks * 95 ~/ 100]}/${samples.last}',
      );
    },
  );
}
