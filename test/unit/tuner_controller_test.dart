import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tuner_flutter/data/preferences/app_preferences.dart';
import 'package:tuner_flutter/domain/instruments/instrument.dart';
import 'package:tuner_flutter/domain/models/musical_note.dart';
import 'package:tuner_flutter/domain/models/tuning_state.dart';
import 'package:tuner_flutter/domain/scala/scala_scale.dart';
import 'package:tuner_flutter/domain/stretch_tuning/predefined_stretch_tunings.dart';
import 'package:tuner_flutter/domain/stretch_tuning/stretch_tuning.dart';
import 'package:tuner_flutter/domain/temperaments/custom_temperament.dart';
import 'package:tuner_flutter/domain/temperaments/predefined_temperament.dart';
import 'package:tuner_flutter/state/tuner_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('TunerController & TunerAppState Tests', () {
    test('initial state has standard defaults', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final state = container.read(tunerControllerProvider);

      expect(state.currentInstrument.name, '6-string guitar');
      expect(state.currentTemperament.name, '12-Tone Equal Temperament');
      expect(state.currentStretchTuning.name, 'No Stretch Tuning');
      expect(state.referenceFrequency, 440.0);
      expect(
        state.referenceNote,
        const MusicalNote(base: BaseNote.a, octave: 4),
      );
      expect(state.preferFlat, false);
      expect(state.preferences.scientificMode, false);
      expect(state.targetNote, const MusicalNote(base: BaseNote.e, octave: 2));
      expect(state.targetFrequency, closeTo(82.4068892282, 1e-8));
    });

    test('toggling scientific mode and preferFlat', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(tunerControllerProvider.notifier);

      notifier.setScientificMode(true);
      expect(
        container.read(tunerControllerProvider).preferences.scientificMode,
        true,
      );

      notifier.togglePreferFlat();
      expect(container.read(tunerControllerProvider).preferFlat, true);

      notifier.setThemeMode(ThemeMode.dark);
      expect(
        container.read(tunerControllerProvider).preferences.themeMode,
        ThemeMode.dark,
      );
    });

    test('updating reference frequency and reference note', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(tunerControllerProvider.notifier);

      notifier.setReferenceFrequency(442.0);
      expect(container.read(tunerControllerProvider).referenceFrequency, 442.0);

      notifier.setReferenceNote(const MusicalNote(base: BaseNote.c, octave: 4));
      expect(
        container.read(tunerControllerProvider).referenceNote,
        const MusicalNote(base: BaseNote.c, octave: 4),
      );
    });

    test('custom instruments addition, update and deletion', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(tunerControllerProvider.notifier);

      const customInst = Instrument(
        name: 'Custom Banjo',
        strings: [
          MusicalNote(base: BaseNote.g, octave: 4),
          MusicalNote(base: BaseNote.d, octave: 4),
        ],
        stableId: 9999,
      );

      notifier.addCustomInstrument(customInst);
      var state = container.read(tunerControllerProvider);
      expect(state.customInstruments.length, 1);
      expect(state.currentInstrument.name, 'Custom Banjo');

      const updatedInst = Instrument(
        name: 'Custom Banjo 5-string',
        strings: [
          MusicalNote(base: BaseNote.g, octave: 4),
          MusicalNote(base: BaseNote.c, octave: 4),
        ],
        stableId: 9999,
      );

      notifier.updateCustomInstrument(updatedInst);
      state = container.read(tunerControllerProvider);
      expect(state.currentInstrument.name, 'Custom Banjo 5-string');

      notifier.deleteCustomInstrument(updatedInst);
      state = container.read(tunerControllerProvider);
      expect(state.customInstruments, isEmpty);
    });

    test('invalid Scala import leaves the custom library unchanged', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(tunerControllerProvider.notifier);
      const content =
          'Valid\n2\n700.0\n2/1\nDescending\n3\n700.0\n100.0\n2/1\n';
      expect(notifier.importCustomTemperamentsFromScl(content), isEmpty);
      expect(
        container.read(tunerControllerProvider).customTemperaments,
        isEmpty,
      );
    });

    test('feedPitch and acoustics updates', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(tunerControllerProvider.notifier);

      notifier.feedPitch(440.0, TuningState.inTune);
      var state = container.read(tunerControllerProvider);
      expect(state.currentFrequency, 440.0);
      expect(state.tuningState, TuningState.inTune);

      notifier.feedPitch(null);
      state = container.read(tunerControllerProvider);
      expect(state.currentFrequency, isNull);
    });

    test('temperament and stretch tuning selection', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(tunerControllerProvider.notifier);
      final pyth = PredefinedTemperaments.pythagorean();
      final railsback = PredefinedStretchTunings.railsback();

      notifier.setCurrentTemperament(pyth);
      expect(
        container.read(tunerControllerProvider).currentTemperament.name,
        pyth.name,
      );

      notifier.setCurrentStretchTuning(railsback);
      expect(
        container.read(tunerControllerProvider).currentStretchTuning.name,
        railsback.name,
      );
    });

    test('updating the active custom stretch curve refreshes the target', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(tunerControllerProvider.notifier);
      final original = StretchTuning(
        name: 'Original',
        unstretchedFrequencies: const [80.0, 440.0],
        stretchInCents: const [0.0, 3.0],
        stableId: 1001,
      );
      final updated = StretchTuning(
        name: 'Updated',
        unstretchedFrequencies: const [80.0, 440.0],
        stretchInCents: const [0.0, 13.0],
        stableId: 1001,
      );

      notifier.setCustomStretchTunings([original]);
      notifier.setCurrentStretchTuning(original);
      final previousTarget = container
          .read(tunerControllerProvider)
          .targetFrequency;
      notifier.setCustomStretchTunings([updated]);
      final state = container.read(tunerControllerProvider);
      expect(state.currentStretchTuning, same(updated));
      expect(state.preferences.stretchTuningName, 'Updated');
      expect(state.targetFrequency, isNot(previousTarget));

      notifier.setCustomStretchTunings([]);
      final resetState = container.read(tunerControllerProvider);
      expect(resetState.currentStretchTuning.name, 'No Stretch Tuning');
      expect(resetState.targetFrequency, closeTo(82.4068892282, 1e-8));
    });

    test('duplicate tuning names restore by stable ID after restart', () async {
      final prefs = AppPreferences();
      final firstContainer = ProviderContainer();
      addTearDown(firstContainer.dispose);
      final notifier = firstContainer.read(tunerControllerProvider.notifier);
      notifier.initializeWithPreferences(prefs, startAudio: false);

      CustomTemperament scale(int id, double firstInterval) =>
          CustomTemperament.fromScalaScale(
            ScalaScale(
              name: 'Duplicate',
              intervals: [
                ScalaPitchInterval.fromCents(firstInterval),
                ScalaPitchInterval.fromCents(1200),
              ],
            ),
            stableId: id,
          );
      notifier.addCustomTemperament(scale(-101, 500));
      notifier.addCustomTemperament(scale(-102, 600));

      StretchTuning curve(int id, double cents) => StretchTuning(
        name: 'Same Curve',
        unstretchedFrequencies: const [80, 440],
        stretchInCents: [0, cents],
        stableId: id,
      );
      final firstCurve = curve(101, 3);
      final secondCurve = curve(102, 13);
      notifier.setCustomStretchTunings([firstCurve, secondCurve]);
      notifier.setCurrentStretchTuning(secondCurve);
      await Future<void>.delayed(Duration.zero);

      final stored = await SharedPreferences.getInstance();
      expect(stored.getInt('pref_current_temperament_id'), -102);
      expect(stored.getInt('pref_current_stretch_tuning_id'), 102);
      expect(
        stored.getString('pref_custom_temperaments_scl'),
        contains('stableId=-102'),
      );

      final restoredPrefs = AppPreferences();
      await restoredPrefs.load();
      final restarted = ProviderContainer();
      addTearDown(restarted.dispose);
      final restartedNotifier = restarted.read(
        tunerControllerProvider.notifier,
      );
      restartedNotifier.initializeWithPreferences(
        restoredPrefs,
        startAudio: false,
      );
      await restartedNotifier.loadCustomTemperaments();
      await restartedNotifier.loadCustomStretchTunings();
      var restored = restarted.read(tunerControllerProvider);
      expect(restored.currentTemperament.stableId, -102);
      expect(restored.currentStretchTuning.stableId, 102);

      restartedNotifier.setReferenceFrequency(442);
      restored = restarted.read(tunerControllerProvider);
      expect(restored.currentTemperament.stableId, -102);
      expect(restored.currentStretchTuning.stableId, 102);
    });
  });
}
