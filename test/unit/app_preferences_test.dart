import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tuner_flutter/data/preferences/app_preferences.dart';
import 'package:tuner_flutter/domain/models/dsp_enums.dart';
import 'package:tuner_flutter/domain/models/musical_note.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AppPreferences Unit Tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('Initializes with standard defaults', () {
      final pref = AppPreferences();
      expect(pref.themeMode, ThemeMode.system);
      expect(pref.language, isNull);
      expect(pref.keepScreenOn, isTrue);
      expect(pref.referenceFrequency, 440.0);
      expect(pref.temperamentName, 'EDO 12');
      expect(pref.toleranceInCents, 10);
      expect(pref.preferFlat, isFalse);
      expect(pref.notationType, 'Standard (C D E)');
      expect(pref.octaveNotation, 'Scientific');
      expect(pref.pitchAlgorithm, PitchAlgorithm.mpm);
      expect(pref.acousticWeighting, AcousticWeightingMode.none);
      expect(pref.windowSize, 4096);
      expect(pref.windowSizeExponent, 12);
      expect(pref.windowingFunction, WindowingFunction.hanning);
      expect(pref.scientificMode, isFalse);
      expect(pref.displayOnLockScreen, isFalse);
    });

    test('Save and load roundtrip', () async {
      final pref = AppPreferences();
      pref.toleranceInCents = 15;
      pref.pitchAlgorithm = PitchAlgorithm.twm;
      pref.scientificMode = true;
      pref.themeMode = ThemeMode.dark;
      pref.language = 'zh';
      pref.notationType = 'Solfège';
      pref.octaveNotation = 'Helmholtz';
      pref.displayOnLockScreen = true;
      await pref.save();

      final reloaded = AppPreferences();
      await reloaded.load();

      expect(reloaded.toleranceInCents, 15);
      expect(reloaded.pitchAlgorithm, PitchAlgorithm.twm);
      expect(reloaded.scientificMode, isTrue);
      expect(reloaded.themeMode, ThemeMode.dark);
      expect(reloaded.language, 'zh');
      expect(reloaded.notationType, 'Solfège');
      expect(reloaded.octaveNotation, 'Helmholtz');
      expect(reloaded.displayOnLockScreen, isTrue);
    });

    test(
      'Every persisted preference survives a fresh instance reload',
      () async {
        final pref = AppPreferences()
          ..themeMode = ThemeMode.light
          ..language = 'fr'
          ..keepScreenOn = false
          ..referenceFrequency = 442.5
          ..referenceNote = const MusicalNote(
            base: BaseNote.c,
            modifier: NoteModifier.sharp,
            octave: 5,
            enharmonicBase: BaseNote.d,
            enharmonicModifier: NoteModifier.flat,
            customName: 'Do♯',
          )
          ..temperamentName = 'EDO 72'
          ..toleranceInCents = 4
          ..preferFlat = true
          ..notationType = 'Solfège'
          ..octaveNotation = 'Helmholtz Numbered'
          ..chromaticAsStaff = true
          ..sensitivity = 73
          ..pitchAlgorithm = PitchAlgorithm.hybridJacobsen
          ..acousticWeighting = AcousticWeightingMode.cWeighting
          ..octaveJumpGate = false
          ..medianFilter = false
          ..mpmCutoffClarity = 0.63
          ..mpmPeakThresholdRatio = 0.91
          ..twmMaxHarmonics = 17
          ..twmInharmonicity = 0.0015
          ..twmMaxMismatchError = 0.31
          ..showStaffTargetNote = false
          ..showStaffCurrentNote = false
          ..scientificMode = true
          ..numMovingAverage = 8
          ..stretchTuningName = 'Piano stretch'
          ..windowSizeExponent = 12
          ..windowingFunction = WindowingFunction.hamming
          ..overlapPercent = 67
          ..pitchHistoryDuration = 7.5
          ..pitchHistoryNumFaultyValues = 5
          ..waveWriterDuration = 3
          ..displayOnLockScreen = true
          ..waveformStrokeWidth = 3.5;
        await pref.save();

        final reloaded = AppPreferences();
        await reloaded.load();
        expect(reloaded.themeMode, ThemeMode.light);
        expect(reloaded.language, 'fr');
        expect(reloaded.keepScreenOn, isFalse);
        expect(reloaded.referenceFrequency, 442.5);
        expect(reloaded.referenceNote, pref.referenceNote);
        expect(reloaded.temperamentName, 'EDO 72');
        expect(reloaded.toleranceInCents, 4);
        expect(reloaded.preferFlat, isTrue);
        expect(reloaded.notationType, 'Solfège');
        expect(reloaded.octaveNotation, 'Helmholtz Numbered');
        expect(reloaded.chromaticAsStaff, isTrue);
        expect(reloaded.sensitivity, 73);
        expect(reloaded.pitchAlgorithm, PitchAlgorithm.hybridJacobsen);
        expect(reloaded.acousticWeighting, AcousticWeightingMode.cWeighting);
        expect(reloaded.octaveJumpGate, isFalse);
        expect(reloaded.medianFilter, isFalse);
        expect(reloaded.mpmCutoffClarity, 0.63);
        expect(reloaded.mpmPeakThresholdRatio, 0.91);
        expect(reloaded.twmMaxHarmonics, 17);
        expect(reloaded.twmInharmonicity, 0.0015);
        expect(reloaded.twmMaxMismatchError, 0.31);
        expect(reloaded.showStaffTargetNote, isFalse);
        expect(reloaded.showStaffCurrentNote, isFalse);
        expect(reloaded.scientificMode, isTrue);
        expect(reloaded.numMovingAverage, 8);
        expect(reloaded.stretchTuningName, 'Piano stretch');
        expect(reloaded.windowSize, 4096);
        expect(reloaded.windowingFunction, WindowingFunction.hamming);
        expect(reloaded.overlapPercent, 67);
        expect(reloaded.pitchHistoryDuration, 7.5);
        expect(reloaded.pitchHistoryNumFaultyValues, 5);
        expect(reloaded.waveWriterDuration, 3);
        expect(reloaded.displayOnLockScreen, isTrue);
        expect(reloaded.waveformStrokeWidth, 3.5);
      },
    );

    test('Setters notify listeners and update values', () {
      final pref = AppPreferences();
      int notifyCount = 0;
      pref.addListener(() => notifyCount++);

      pref.setLanguage('de');
      expect(pref.language, 'de');
      expect(notifyCount, 1);

      pref.setNotationType('International');
      expect(pref.notationType, 'International');
      expect(notifyCount, 2);

      pref.setOctaveNotation('Helmholtz Numbered');
      expect(pref.octaveNotation, 'Helmholtz Numbered');
      expect(notifyCount, 3);

      pref.setDisplayOnLockScreen(true);
      expect(pref.displayOnLockScreen, isTrue);
      expect(notifyCount, 4);

      pref.setKeepScreenOn(false);
      expect(pref.keepScreenOn, isFalse);
      expect(notifyCount, 5);
    });

    test('resetToDefaults restores default values', () async {
      final pref = AppPreferences();
      pref.toleranceInCents = 20;
      pref.scientificMode = true;
      pref.pitchAlgorithm = PitchAlgorithm.classic;
      pref.language = 'fr';
      pref.notationType = 'Solfège';
      pref.octaveNotation = 'Helmholtz';
      pref.displayOnLockScreen = true;

      await pref.resetToDefaults();

      expect(pref.toleranceInCents, 10);
      expect(pref.scientificMode, isFalse);
      expect(pref.pitchAlgorithm, PitchAlgorithm.mpm);
      expect(pref.language, isNull);
      expect(pref.notationType, 'Standard (C D E)');
      expect(pref.octaveNotation, 'Scientific');
      expect(pref.displayOnLockScreen, isFalse);
    });
  });
}
