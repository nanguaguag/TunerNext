import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tuner_flutter/audio/audio_pipeline_coordinator.dart';
import 'package:tuner_flutter/audio/mock_audio_source.dart';
import 'package:tuner_flutter/data/preferences/app_preferences.dart';
import 'package:tuner_flutter/domain/instruments/instrument.dart';
import 'package:tuner_flutter/domain/instruments/instrument_icon.dart';
import 'package:tuner_flutter/domain/instruments/predefined_instruments.dart';
import 'package:tuner_flutter/domain/models/dsp_enums.dart';
import 'package:tuner_flutter/domain/models/musical_note.dart';
import 'package:tuner_flutter/domain/scala/scala_scale.dart';
import 'package:tuner_flutter/domain/stretch_tuning/stretch_tuning.dart';
import 'package:tuner_flutter/domain/temperaments/custom_temperament.dart';
import 'package:tuner_flutter/domain/temperaments/predefined_temperament.dart';
import 'package:tuner_flutter/dsp/pipeline/tuner_dsp_pipeline.dart';
import 'package:tuner_flutter/main.dart';
import 'package:tuner_flutter/state/tuner_controller.dart';
import 'package:tuner_flutter/ui/plot/autocorrelation_plot.dart';
import 'package:tuner_flutter/ui/plot/spectrum_plot.dart';
import 'package:tuner_flutter/ui/preferences/preference_dialogs.dart';
import 'package:tuner_flutter/ui/screens/preferences_screen.dart';

Float32List _sineWave(
  double freq, {
  int sampleRate = 44100,
  int length = 2048,
}) {
  final out = Float32List(length);
  for (var i = 0; i < length; i++) {
    out[i] = 0.5 * math.sin(2 * math.pi * freq * i / sampleRate);
  }
  return out;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Slice F1: Shell settings, theme, lockscreen, and full reset', () {
    test('numFaultyValues controls outlier jump confirmation count', () {
      final frameA4 = _sineWave(440.0);
      final frameA5 = _sineWave(880.0);

      final immediate = TunerDspPipeline(
        frameSize: 2048,
        algorithm: PitchAlgorithm.mpm,
        numFaultyValues: 1,
        useMedianFilter: false,
        useOctaveJumpGate: false,
      );
      immediate.process(frameA4, sampleRate: 44100, hopSize: 441);
      final resImmediate = immediate.process(
        frameA5,
        sampleRate: 44100,
        hopSize: 441,
      );
      expect(resImmediate.smoothedFrequency, closeTo(880.0, 5.0));

      final strict = TunerDspPipeline(
        frameSize: 2048,
        algorithm: PitchAlgorithm.mpm,
        numFaultyValues: 5,
        useMedianFilter: false,
        useOctaveJumpGate: false,
      );
      strict.process(frameA4, sampleRate: 44100, hopSize: 441);
      for (var i = 0; i < 4; i++) {
        final held = strict.process(frameA5, sampleRate: 44100, hopSize: 441);
        expect(held.smoothedFrequency, closeTo(440.0, 5.0));
      }
      final jumped = strict.process(frameA5, sampleRate: 44100, hopSize: 441);
      expect(jumped.smoothedFrequency, closeTo(880.0, 5.0));
    });

    test(
      'AudioPipelineCoordinator wires windowing and numFaultyValues',
      () async {
        final prefs = AppPreferences()
          ..windowingFunction = WindowingFunction.hamming
          ..pitchHistoryNumFaultyValues = 1;
        late MockAudioSource mock;
        final coord = AudioPipelineCoordinator(
          audioSourceFactory: (sr) {
            mock = MockAudioSource(
              sampleRate: sr,
              initialSignal: MockSineWaveSignal(
                frequency: 440.0,
                amplitude: 0.6,
              ),
              isRealtime: false,
            );
            return mock;
          },
        );

        await coord.start(preferences: prefs);
        addTearDown(coord.dispose);

        prefs.setWindowingFunction(WindowingFunction.tophat);
        prefs.setPitchHistoryNumFaultyValues(4);
        coord.reconfigure(prefs);

        final futureResult = coord.analysisStream.first;
        for (var i = 0; i < 6; i++) {
          mock.pushFrame();
        }
        final result = await futureResult;
        expect(result.isSilence, isFalse);
        expect(result.smoothedFrequency, closeTo(440.0, 2.0));
      },
    );

    testWidgets(
      'PreferencesScreen exposes TWM inharmonicity slider and AppearanceDialog toggles',
      (tester) async {
        tester.view.physicalSize = const Size(800, 3600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final prefs = AppPreferences()..pitchAlgorithm = PitchAlgorithm.twm;
        await tester.pumpWidget(
          MaterialApp(home: PreferencesScreen(preferences: prefs)),
        );
        await tester.pumpAndSettle();

        expect(find.text('String Inharmonicity (B)'), findsOneWidget);
        final sliderFinder = find.descendant(
          of: find
              .ancestor(
                of: find.text('String Inharmonicity (B)'),
                matching: find.byType(Column),
              )
              .first,
          matching: find.byType(Slider),
        );
        expect(sliderFinder, findsOneWidget);
        await tester.drag(sliderFinder, const Offset(150, 0));
        await tester.pumpAndSettle();
        expect(prefs.twmInharmonicity, greaterThan(0.0));

        // Open AppearanceDialog (Theme) and toggle pureBlack + useSystemColor
        await tester.tap(find.text('Theme'));
        await tester.pumpAndSettle();
        expect(find.byType(AppearanceDialog), findsOneWidget);

        await tester.tap(find.text('Black background in dark mode'));
        await tester.pumpAndSettle();
        expect(prefs.pureBlack, isTrue);

        await tester.tap(find.text('Color accents from system'));
        await tester.pumpAndSettle();
        expect(prefs.useSystemColor, isFalse);

        await tester.pageBack();
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'TunerApp applies Pure Black OLED dark theme and system accent seed',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final methodCalls = <MethodCall>[];
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(TunerController.platformChannel, (
              call,
            ) async {
              methodCalls.add(call);
              if (call.method == 'getSystemAccentColor') {
                return 0xFF2E7D32;
              }
              return null;
            });
        addTearDown(() {
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMethodCallHandler(TunerController.platformChannel, null);
        });

        final prefs = AppPreferences()
          ..themeMode = ThemeMode.dark
          ..pureBlack = true
          ..displayOnLockScreen = true;

        await tester.pumpWidget(
          ProviderScope(child: TunerApp(initialPreferences: prefs)),
        );
        await tester.pumpAndSettle();

        final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
        expect(app.themeMode, ThemeMode.dark);
        expect(app.darkTheme?.scaffoldBackgroundColor, Colors.black);
        expect(app.darkTheme?.colorScheme.surface, Colors.black);
        expect(
          methodCalls.any(
            (c) =>
                c.method == 'setDisplayOnLockScreen' &&
                (c.arguments as Map)['enabled'] == true,
          ),
          isTrue,
        );
      },
    );

    test(
      'TunerController.resetAllSettings restores settings and preserves custom assets',
      () async {
        final prefs = AppPreferences()
          ..rootNote = const MusicalNote(base: BaseNote.f, octave: 4)
          ..referenceNote = const MusicalNote(base: BaseNote.c, octave: 5)
          ..referenceFrequency = 442.0
          ..pureBlack = true
          ..displayOnLockScreen = true;

        final container = ProviderContainer();
        addTearDown(container.dispose);

        final notifier = container.read(tunerControllerProvider.notifier);
        notifier.initializeWithPreferences(prefs, startAudio: false);

        notifier.addCustomInstrument(
          const Instrument(
            stableId: 9001,
            name: 'Custom Harp',
            icon: InstrumentIcon.harp,
            strings: [MusicalNote(base: BaseNote.c, octave: 4)],
          ),
        );
        notifier.addCustomTemperament(
          CustomTemperament.fromScalaScale(
            ScalaScale(
              name: 'Custom 5',
              description: '5-tone',
              intervals: [
                ScalaPitchInterval.fromCents(240.0),
                ScalaPitchInterval.fromCents(480.0),
                ScalaPitchInterval.fromCents(720.0),
                ScalaPitchInterval.fromCents(960.0),
                ScalaPitchInterval.fromCents(1200.0),
              ],
            ),
            stableId: -9001,
          ),
        );
        notifier.setCustomStretchTunings([
          StretchTuning(
            name: 'Custom Stretch',
            description: 'Custom',
            unstretchedFrequencies: const [100.0, 440.0],
            stretchInCents: const [-5.0, 0.0],
            stableId: 9001,
          ),
        ]);

        await notifier.resetAllSettings();
        final after = container.read(tunerControllerProvider);

        expect(after.rootNote, const MusicalNote(base: BaseNote.c, octave: 4));
        expect(
          after.referenceNote,
          const MusicalNote(base: BaseNote.a, octave: 4),
        );
        expect(after.referenceFrequency, 440.0);
        expect(after.currentInstrument, PredefinedInstruments.guitarStandard);
        expect(after.customInstruments.single.name, 'Custom Harp');
        expect(after.customTemperaments.single.name, 'Custom 5');
        expect(after.customStretchTunings.single.name, 'Custom Stretch');
        expect(
          after.currentTemperament.name,
          PredefinedTemperaments.edo12().name,
        );
        expect(after.preferences.pureBlack, isFalse);
        expect(after.preferences.displayOnLockScreen, isFalse);

        final stored = await SharedPreferences.getInstance();
        expect(stored.getString('pref_custom_instruments_data'), isNotEmpty);
        expect(stored.getString('pref_custom_temperaments_scl'), isNotEmpty);
        expect(
          stored.getString('pref_custom_stretch_tunings_data'),
          isNotEmpty,
        );
        expect(stored.getInt('pref_current_temperament_id'), isNull);
        expect(stored.getInt('pref_current_stretch_tuning_id'), isNull);

        final restarted = ProviderContainer();
        addTearDown(restarted.dispose);
        final restartedNotifier = restarted.read(
          tunerControllerProvider.notifier,
        );
        restartedNotifier.initializeWithPreferences(
          AppPreferences(),
          startAudio: false,
        );
        await restartedNotifier.loadCustomInstruments();
        await restartedNotifier.loadCustomTemperaments();
        await restartedNotifier.loadCustomStretchTunings();
        final restored = restarted.read(tunerControllerProvider);
        expect(restored.customInstruments.single.name, 'Custom Harp');
        expect(restored.customTemperaments.single.name, 'Custom 5');
        expect(restored.customStretchTunings.single.name, 'Custom Stretch');
        expect(
          restored.currentInstrument,
          PredefinedInstruments.guitarStandard,
        );
      },
    );

    testWidgets(
      'SpectrumPlot and AutocorrelationPlot update CustomPaint when lineWidth changes',
      (tester) async {
        final spec = Float32List(65)..[10] = 0.8;
        final corr = Float32List(64)..[0] = 1.0;

        await tester.pumpWidget(
          MaterialApp(
            home: Column(
              children: [
                SizedBox(
                  width: 300,
                  height: 150,
                  child: SpectrumPlot(spectrum: spec, lineWidth: 1.5),
                ),
                SizedBox(
                  width: 300,
                  height: 150,
                  child: AutocorrelationPlot(correlation: corr, lineWidth: 1.5),
                ),
              ],
            ),
          ),
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Column(
              children: [
                SizedBox(
                  width: 300,
                  height: 150,
                  child: SpectrumPlot(spectrum: spec, lineWidth: 4.5),
                ),
                SizedBox(
                  width: 300,
                  height: 150,
                  child: AutocorrelationPlot(correlation: corr, lineWidth: 4.5),
                ),
              ],
            ),
          ),
        );

        expect(
          tester.widget<SpectrumPlot>(find.byType(SpectrumPlot)).lineWidth,
          4.5,
        );
        expect(
          tester
              .widget<AutocorrelationPlot>(find.byType(AutocorrelationPlot))
              .lineWidth,
          4.5,
        );
      },
    );
  });
}
