// Copyright 2026 Tuner Project Authors. All rights reserved.
// Use of this source code is governed by a GNU-style license that can be
// found in the LICENSE file.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tuner_flutter/data/preferences/app_preferences.dart';
import 'package:tuner_flutter/domain/temperaments/predefined_temperament.dart';
import 'package:tuner_flutter/domain/tuning/frequency_to_note_converter.dart';
import 'package:tuner_flutter/state/tuner_controller.dart';
import 'package:tuner_flutter/state/tuner_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Temperament Lookup & PredefinedTemperaments Tests', () {
    test(
      'findByName finds 12-EDO, historical, and arbitrary EDO temperaments',
      () {
        final edo12 = PredefinedTemperaments.findByName('12-EDO');
        expect(edo12.size, equals(12));
        expect(edo12.equalOctaveDivision, equals(12));

        final meantone = PredefinedTemperaments.findByName(
          '1/4-Comma Meantone',
        );
        expect(meantone.name, equals('1/4-Comma Meantone'));
        expect(meantone.size, equals(12));

        final pythagorean = PredefinedTemperaments.findByName('Pythagorean');
        expect(pythagorean.name, equals('Pythagorean Tuning'));

        final edo19 = PredefinedTemperaments.findByName('Equal temperament 19');
        expect(edo19.size, equals(19));
        expect(edo19.equalOctaveDivision, equals(19));

        final edo31 = PredefinedTemperaments.findByName('EDO 31');
        expect(edo31.size, equals(31));
        expect(edo31.equalOctaveDivision, equals(31));

        // Unknown name falls back to 12-EDO
        final fallback = PredefinedTemperaments.findByName(
          'Non-existent temperament',
        );
        expect(fallback.equalOctaveDivision, equals(12));
      },
    );

    test('findByStableId finds predefined temperaments accurately', () {
      final t1 = PredefinedTemperaments.findByStableId(1);
      expect(t1.equalOctaveDivision, equals(12));

      final t4 = PredefinedTemperaments.findByStableId(4);
      expect(t4.name, equals('1/4-Comma Meantone'));

      final t19 = PredefinedTemperaments.findByStableId(1019);
      expect(t19.size, equals(19));
    });

    test(
      'EqualTemperament non-12 notes have unique microtonal custom names',
      () {
        final edo19 = PredefinedTemperaments.findByName('EDO 19');
        final notes = edo19.notes;
        expect(notes.length, equals(19));

        // Ensure every single note name in the 19-EDO scale is distinct!
        final names = notes.map((n) => n.name).toSet();
        expect(names.length, equals(19));

        final converter = FrequencyToNoteConverter(
          temperament: edo19,
          referenceFrequency: 440.0,
        );
        for (int i = 0; i < 19; i++) {
          final note = converter.getNoteOfIndex(i);
          final index = converter.getNoteIndex(note);
          expect(index, equals(i));
        }
      },
    );
  });

  group('TunerController Temperament Persistence & State Synchronization', () {
    test(
      'Booting with saved non-12 temperament restores active state and converter',
      () async {
        SharedPreferences.setMockInitialValues({
          'pref_temperament_name': '1/4-Comma Meantone',
        });
        final prefs = AppPreferences();
        await prefs.load();
        expect(prefs.temperamentName, equals('1/4-Comma Meantone'));

        // 1. TunerAppState.initial restores the saved temperament
        final state = TunerAppState.initial(preferences: prefs);
        expect(state.currentTemperament.name, equals('1/4-Comma Meantone'));

        // 2. Controller initializeWithPreferences restores and rebuilds converter
        final container = ProviderContainer();
        addTearDown(container.dispose);
        final controller = container.read(tunerControllerProvider.notifier);
        controller.initializeWithPreferences(prefs, startAudio: false);
        expect(
          container.read(tunerControllerProvider).currentTemperament.name,
          equals('1/4-Comma Meantone'),
        );
      },
    );

    test(
      'setCurrentTemperament updates state and saves to AppPreferences',
      () async {
        final prefs = AppPreferences();
        await prefs.load();

        final container = ProviderContainer();
        addTearDown(container.dispose);
        final controller = container.read(tunerControllerProvider.notifier);
        controller.initializeWithPreferences(prefs, startAudio: false);
        expect(
          container
              .read(tunerControllerProvider)
              .currentTemperament
              .equalOctaveDivision,
          equals(12),
        );

        final meantone = PredefinedTemperaments.findByName(
          '1/4-Comma Meantone',
        );
        controller.setCurrentTemperament(meantone);

        expect(
          container.read(tunerControllerProvider).currentTemperament.name,
          equals('1/4-Comma Meantone'),
        );
        expect(prefs.temperamentName, equals('1/4-Comma Meantone'));
      },
    );

    test(
      'Setting temperament on AppPreferences updates TunerController via listener',
      () async {
        final prefs = AppPreferences();
        await prefs.load();

        final container = ProviderContainer();
        addTearDown(container.dispose);
        final controller = container.read(tunerControllerProvider.notifier);
        controller.initializeWithPreferences(prefs, startAudio: false);

        // Change through preferences (e.g. from PreferencesScreen)
        prefs.setTemperamentName('Pythagorean Tuning');

        expect(
          container.read(tunerControllerProvider).currentTemperament.name,
          equals('Pythagorean Tuning'),
        );
      },
    );
  });
}
