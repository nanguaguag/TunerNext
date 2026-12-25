import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tuner_flutter/audio/audio_file_loader.dart';
import 'package:tuner_flutter/audio/metronome_mixer.dart';
import 'package:tuner_flutter/audio/metronome_player.dart';
import 'package:tuner_flutter/audio/sound_samples.dart';
import 'package:tuner_flutter/audio/wave_writer.dart';
import 'package:tuner_flutter/core/share/share_helper.dart';
import 'package:tuner_flutter/data/preferences/app_preferences.dart';
import 'package:tuner_flutter/data/scene_files.dart';
import 'package:tuner_flutter/domain/metronome/rhythm.dart';
import 'package:tuner_flutter/domain/metronome/sound_bank.dart';
import 'package:tuner_flutter/l10n/app_localizations.dart';
import 'package:tuner_flutter/main.dart';
import 'package:tuner_flutter/state/metronome_controller.dart';
import 'package:tuner_flutter/ui/metronome/metronome_screen.dart';
import 'package:tuner_flutter/ui/metronome/practice_tabs.dart';
import 'package:tuner_flutter/ui/metronome/scenes_screen.dart';
import 'package:tuner_flutter/ui/metronome/sound_bank_editor.dart';
import 'package:tuner_flutter/ui/preferences/preference_dialogs.dart';
import 'package:tuner_flutter/ui/screens/about_screen.dart';
import 'package:tuner_flutter/ui/screens/preferences_screen.dart';

class _FallbackShareSceneFiles extends SceneFiles {
  const _FallbackShareSceneFiles();

  @override
  Future<ShareResult> share(String contents) async => ShareResult(
    status: ShareStatus.savedFallback,
    fileName: 'metronome-scenes.txt',
    byteCount: contents.length,
    savedUri: Uri.file('/tmp/metronome-scenes.txt'),
  );
}

class _StubMetronomeOutput implements MetronomeOutput {
  bool playing = false;
  int playCalls = 0;
  int stopCalls = 0;

  @override
  void setBank(Map<Drum, Float32List> samples) {}

  @override
  void prepare() {}

  @override
  Future<void> play(
    Score score,
    void Function(Playhead) onPosition, {
    bool once = false,
    Float32List? preview,
  }) async {
    playing = true;
    playCalls++;
    while (playing) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
  }

  @override
  void update(Score score) {}

  @override
  void setVolume(double scaling) {}

  @override
  Future<void> stop() async {
    stopCalls++;
    playing = false;
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  for (final platform in [
    TargetPlatform.macOS,
    TargetPlatform.windows,
    TargetPlatform.linux,
    TargetPlatform.iOS,
  ]) {
    testWidgets(
      '$platform boots into unified PracticeTabs with 3 tabs and merged settings',
      (tester) async {
        debugDefaultTargetPlatformOverride = platform;
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });
        try {
          await tester.pumpWidget(
            ProviderScope(
              child: TunerApp(initialPreferences: AppPreferences()),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.byType(PracticeTabs), findsOneWidget);
          expect(find.byKey(const Key('tuner-tab')), findsOneWidget);
          expect(find.byKey(const Key('metronome-tab')), findsOneWidget);
          expect(find.byKey(const Key('settings-tab')), findsOneWidget);

          // No duplicate AppBar settings icon on the Tuner tab; only the bottom bar has it.
          expect(find.byIcon(Icons.settings_outlined), findsOneWidget);

          await tester.tap(find.byKey(const Key('metronome-tab')));
          await tester.pumpAndSettle();
          expect(find.byType(MetronomeScreen), findsOneWidget);

          await tester.tap(find.byKey(const Key('settings-tab')));
          await tester.pumpAndSettle();
          expect(find.byType(PreferencesScreen), findsOneWidget);
        } finally {
          debugDefaultTargetPlatformOverride = null;
        }
      },
    );
  }

  testWidgets(
    'Desktop PracticeTabs skips Android transport and survives hidden lifecycle',
    (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final output = _StubMetronomeOutput();
      try {
        await tester.pumpWidget(
          ProviderScope(child: TunerApp(initialPreferences: AppPreferences())),
        );
        await tester.pumpAndSettle();

        // Switch to metronome via Cmd+2 on macOS.
        await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
        await tester.sendKeyDownEvent(LogicalKeyboardKey.digit2);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.digit2);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
        await tester.pumpAndSettle();
        expect(find.byType(MetronomeScreen), findsOneWidget);

        final metroController = tester
            .widget<MetronomeScreen>(find.byType(MetronomeScreen))
            .controller;
        expect(metroController.transport, isNull);

        // Escape returns to Tuner tab on desktop.
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.byType(MetronomeScreen), findsNothing);

        // Verify desktop lifecycle with stub output: hidden keeps playing, detached stops.
        final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              localizationsDelegates: app.localizationsDelegates,
              supportedLocales: app.supportedLocales,
              home: PracticeTabs(
                tuner: const SizedBox.shrink(),
                output: output,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('metronome-tab')));
        await tester.pumpAndSettle();

        // Toggle play via Space shortcut on Metronome tab.
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pump(const Duration(milliseconds: 30));
        expect(output.playing, isTrue);

        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
        await tester.pump(const Duration(milliseconds: 30));
        expect(output.playing, isTrue);

        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.detached,
        );
        await tester.pump(const Duration(milliseconds: 30));
        expect(output.playing, isFalse);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    },
  );

  testWidgets('Desktop CLI launch arguments import scenes archive', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final tempDir = Directory.systemTemp.createTempSync('tuner_cli_import_');
    addTearDown(() => tempDir.deleteSync(recursive: true));
    final fixture = File('test/fixtures/metronome/scenes-6.2.0.txt');
    final copy = File('${tempDir.path}/cli-scenes.txt');
    copy.writeAsBytesSync(fixture.readAsBytesSync());

    try {
      await tester.pumpWidget(
        ProviderScope(
          child: TunerApp(
            initialPreferences: AppPreferences(),
            initialLaunchArgs: [copy.path],
          ),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ScenesScreen), findsOneWidget);
      final c = tester
          .widget<ScenesScreen>(find.byType(ScenesScreen))
          .controller;
      expect(c.scenes.map((s) => s.title), ['摇摆 🎵', 'Test title 2']);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  test(
    'AudioFileLoader.decodeMetronomeSound falls back to local WAV and detects >5s truncation',
    () async {
      final tempDir = await Directory.systemTemp.createTemp('tuner_metro_wav_');
      addTearDown(() => tempDir.delete(recursive: true));
      final wavFile = File('${tempDir.path}/six_seconds.wav');
      const rate = 8000;
      final sixSeconds = Float32List(rate * 6);
      for (var i = 0; i < sixSeconds.length; i++) {
        sixSeconds[i] = i.isEven ? 0.25 : -0.25;
      }
      await wavFile.writeAsBytes(
        WaveWriter.encodeWavBytes(data: sixSeconds, sampleRate: rate),
      );

      final decoded = await AudioFileLoader.decodeMetronomeSound(
        Uri.file(wavFile.path),
      );
      expect(decoded.sampleRate, rate);
      expect(decoded.samples.length, rate * 5 + 1);

      final clip = SoundSamples.prepare(decoded);
      expect(clip.shortened, isTrue);
      expect(clip.samples.length, SoundSamples.rate * SoundSamples.maxSeconds);
    },
  );

  testWidgets(
    'Platform-gated settings hide lockscreen on desktop and system accent on Linux/iOS',
    (tester) async {
      tester.view.physicalSize = const Size(1000, 3600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      // macOS: hides lockscreen, keeps system accent color.
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      try {
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: PreferencesScreen(preferences: AppPreferences()),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Display on lock screen'), findsNothing);
        expect(find.text('Display on Lock Screen'), findsNothing);

        await tester.tap(find.text('Theme'));
        await tester.pumpAndSettle();
        expect(find.byType(AppearanceDialog), findsOneWidget);
        expect(find.text('Color accents from system'), findsOneWidget);
        await tester.tap(find.text('Done'));
        await tester.pumpAndSettle();
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }

      // Linux: hides both lockscreen and system accent color.
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;
      try {
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: PreferencesScreen(preferences: AppPreferences()),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Display on lock screen'), findsNothing);

        await tester.tap(find.text('Theme'));
        await tester.pumpAndSettle();
        expect(find.byType(AppearanceDialog), findsOneWidget);
        expect(find.text('Color accents from system'), findsNothing);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    },
  );

  testWidgets(
    'Desktop SoundBankEditor hides vibration field while preserving stored vibrationMs',
    (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      tester.view.physicalSize = const Size(1000, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final controller = MetronomeController(output: _StubMetronomeOutput());
      addTearDown(controller.dispose);
      try {
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: SoundBankEditor(
              controller: controller,
              initial: SoundBank.percussion,
              title: 'Desktop Bank',
              editId: null,
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('sound-bass')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('sound-option-adjust')));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('sound-volume')), findsOneWidget);
        expect(find.byKey(const Key('sound-vibration')), findsNothing);

        await tester.tap(find.byKey(const Key('sound-confirm')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('bank-save')));
        await tester.pumpAndSettle();

        expect(controller.sounds.custom, hasLength(1));
        expect(
          controller.sounds.custom.single[Drum.bass].vibrationMs,
          SoundBank.percussion[Drum.bass].vibrationMs,
        );
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    },
  );

  testWidgets(
    'ScenesScreen shows saved confirmation SnackBar on desktop ShareStatus.savedFallback',
    (tester) async {
      final controller = MetronomeController(output: _StubMetronomeOutput());
      addTearDown(controller.dispose);
      controller.saveScene('Etude 1', controller.snapshot());

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ScenesScreen(
            controller: controller,
            files: const _FallbackShareSceneFiles(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('scenes-menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Share items'));
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.textContaining('metronome-scenes.txt'), findsOneWidget);
    },
  );

  testWidgets('AboutScreen shows platform metronome audio backend label', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    try {
      await tester.pumpWidget(
        const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AboutScreen(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('WASAPI'), findsOneWidget);
      expect(find.textContaining('48000'), findsOneWidget);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });
}
