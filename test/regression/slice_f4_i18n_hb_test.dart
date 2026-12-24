import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tuner_flutter/data/preferences/app_preferences.dart';
import 'package:tuner_flutter/domain/instruments/predefined_instruments.dart';
import 'package:tuner_flutter/domain/models/musical_note.dart';
import 'package:tuner_flutter/domain/models/note_print_options.dart';
import 'package:tuner_flutter/domain/stretch_tuning/predefined_stretch_tunings.dart';
import 'package:tuner_flutter/domain/temperaments/predefined_temperament.dart';
import 'package:tuner_flutter/l10n/app_localizations.dart';
import 'package:tuner_flutter/state/tuner_state.dart';
import 'package:tuner_flutter/ui/dialogs/reference_note_dialog.dart';
import 'package:tuner_flutter/ui/dialogs/root_note_dialog.dart';
import 'package:tuner_flutter/ui/dialogs/temperament_info_dialog.dart';
import 'package:tuner_flutter/ui/instruments/instrument_editor_screen.dart';
import 'package:tuner_flutter/ui/preferences/notation_screen.dart';
import 'package:tuner_flutter/ui/screens/preferences_screen.dart';
import 'package:tuner_flutter/ui/screens/stretch_tuning_overview_screen.dart';
import 'package:tuner_flutter/ui/stretchtuning/modify_stretch_tuning_line_dialog.dart';

void main() {
  group('Slice F4 — H/B Regional Notation', () {
    const bNatural4 = MusicalNote(base: BaseNote.b, octave: 4);
    const bNatural2 = MusicalNote(base: BaseNote.b, octave: 2);
    const bFlat4 = MusicalNote(
      base: BaseNote.b,
      modifier: NoteModifier.flat,
      octave: 4,
      enharmonicBase: BaseNote.a,
      enharmonicModifier: NoteModifier.sharp,
    );
    const bFlat2 = MusicalNote(
      base: BaseNote.b,
      modifier: NoteModifier.flat,
      octave: 2,
      enharmonicBase: BaseNote.a,
      enharmonicModifier: NoteModifier.sharp,
    );
    const aSharp4 = MusicalNote(
      base: BaseNote.a,
      modifier: NoteModifier.sharp,
      octave: 4,
      enharmonicBase: BaseNote.b,
      enharmonicModifier: NoteModifier.flat,
    );

    test('de, cs, sk, hu, uk render B as H and B-flat as B under Standard', () {
      for (final lang in ['de', 'cs', 'sk', 'hu', 'uk', 'de_DE', 'de-AT']) {
        final opts = NotePrintOptions(
          notationType: NotationType.standard,
          octaveNotation: OctaveNotation.scientific,
          languageCode: lang,
        );
        expect(opts.formatNote(bNatural4), 'H4', reason: 'lang=$lang');
        expect(
          opts.formatNote(bFlat4, preferFlat: true),
          'B4',
          reason: 'lang=$lang',
        );
        expect(
          opts.formatNote(aSharp4, preferFlat: true),
          'B4',
          reason: 'lang=$lang',
        );
        expect(
          opts.formatNote(aSharp4, preferFlat: false),
          'A♯4',
          reason: 'lang=$lang',
        );
      }
    });

    test('German Helmholtz renders H / h\' and B / b\' cleanly', () {
      const helmholtz = NotePrintOptions(
        notationType: NotationType.standard,
        octaveNotation: OctaveNotation.helmholtz,
        languageCode: 'de',
      );
      expect(helmholtz.formatNote(bNatural2), 'H');
      expect(helmholtz.formatNote(bNatural4), "h'");
      expect(helmholtz.formatNote(bFlat2, preferFlat: true), 'B');
      expect(helmholtz.formatNote(bFlat4, preferFlat: true), "b'");
    });

    test('Polish renders B as H and keeps flat accidental on H♭', () {
      const opts = NotePrintOptions(
        notationType: NotationType.standard,
        languageCode: 'pl',
      );
      expect(opts.formatNote(bNatural4), 'H4');
      expect(opts.formatNote(bFlat4, preferFlat: true), 'H♭4');
    });

    test(
      'Romanian regional notation renders lowercase do-re-mi-fa-sol-la-si',
      () {
        const opts = NotePrintOptions(
          notationType: NotationType.standard,
          languageCode: 'ro',
        );
        expect(
          opts.formatNote(const MusicalNote(base: BaseNote.c, octave: 4)),
          'do4',
        );
        expect(opts.formatNote(bNatural4), 'si4');
      },
    );

    test('International notation always uses B/B♭ even in de/cs/hu/pl', () {
      for (final lang in ['de', 'cs', 'hu', 'pl', 'uk', 'ro']) {
        final opts = NotePrintOptions(
          notationType: NotationType.international,
          languageCode: lang,
        );
        expect(opts.formatNote(bNatural4), 'B4', reason: 'lang=$lang');
        expect(
          opts.formatNote(bFlat4, preferFlat: true),
          'B♭4',
          reason: 'lang=$lang',
        );
      }
    });

    test('en, zh, fr keep B/B♭ under Standard notation', () {
      for (final lang in ['en', 'zh', 'fr']) {
        final opts = NotePrintOptions(
          notationType: NotationType.standard,
          languageCode: lang,
        );
        expect(opts.formatNote(bNatural4), 'B4', reason: 'lang=$lang');
        expect(
          opts.formatNote(bFlat4, preferFlat: true),
          'B♭4',
          reason: 'lang=$lang',
        );
      }
    });

    test(
      'TunerAppState.notePrintOptions propagates German preference',
      () async {
        SharedPreferences.setMockInitialValues({'pref_language': 'de'});
        final prefs = AppPreferences();
        await prefs.load();
        final state = TunerAppState.initial(preferences: prefs);
        expect(state.notePrintOptions.formatNote(bNatural4), 'H4');
        expect(
          state.notePrintOptions.formatNote(aSharp4, preferFlat: true),
          'B4',
        );
      },
    );
  });

  group('Slice F4 — ARB Completeness & Integrity', () {
    const locales = [
      'cs',
      'de',
      'es',
      'fr',
      'hu',
      'it',
      'ja',
      'nl',
      'pl',
      'pt',
      'ro',
      'ru',
      'sk',
      'sv',
      'tr',
      'uk',
      'vi',
      'zh',
    ];

    Set<String> extractPlaceholders(String pattern) {
      return RegExp(
        r'\{([a-zA-Z0-9_]+)(?:,|\})',
      ).allMatches(pattern).map((m) => m.group(1)!).toSet();
    }

    test(
      'all 18 non-English base ARBs cover 100% of EN keys with matching placeholders',
      () {
        final enJson =
            jsonDecode(File('lib/l10n/app_en.arb').readAsStringSync())
                as Map<String, dynamic>;
        final enKeys = enJson.keys.where((k) => !k.startsWith('@')).toList();

        for (final lang in locales) {
          final path = 'lib/l10n/app_$lang.arb';
          final arb =
              jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
          for (final key in enKeys) {
            expect(
              arb.containsKey(key),
              isTrue,
              reason: '$path is missing key "$key"',
            );
            final enPh = extractPlaceholders(enJson[key] as String);
            final langPh = extractPlaceholders(arb[key] as String);
            expect(
              langPh,
              enPh,
              reason: '$path key "$key" has mismatched placeholders',
            );
          }

          // Verify substantial genuine translation coverage (not English copies)
          final differingCount = enKeys
              .where((k) => arb[k] != enJson[k])
              .length;
          expect(
            differingCount,
            greaterThan(430),
            reason: '$path has only $differingCount translated entries',
          );
        }
      },
    );

    test('regional H/B ARB metadata matches Kotlin strings', () {
      for (final lang in ['cs', 'de', 'sk', 'hu', 'uk']) {
        final arb =
            jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync())
                as Map<String, dynamic>;
        expect(arb['bNoteName'], 'H', reason: 'lang=$lang');
        expect(arb['bflatNoteName'], 'B', reason: 'lang=$lang');
        expect(
          arb['notationRegionalDescription'],
          'C-D-E-…-H',
          reason: 'lang=$lang',
        );
      }
      final plArb =
          jsonDecode(File('lib/l10n/app_pl.arb').readAsStringSync())
              as Map<String, dynamic>;
      expect(plArb['bNoteName'], 'H');
      expect(plArb['bflatNoteName'], '-');
      expect(plArb['notationRegionalDescription'], 'C-D-E-…-H');
    });
  });

  group('Slice F4 — Localized UI & No Hardcoded English Smoke Tests', () {
    Widget wrapLocalized(String lang, Widget child) {
      return MaterialApp(
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      );
    }

    testWidgets(
      'PreferencesScreen and NotationScreen show localized labels in zh & de',
      (tester) async {
        SharedPreferences.setMockInitialValues({'pref_language': 'de'});
        final prefs = AppPreferences();
        await prefs.load();
        prefs.setReferenceNote(const MusicalNote(base: BaseNote.b, octave: 4));

        await tester.pumpWidget(
          wrapLocalized('de', PreferencesScreen(preferences: prefs)),
        );
        await tester.pumpAndSettle();

        expect(find.text('Einstellungen'), findsOneWidget);
        expect(find.textContaining('H4 = 440.0 Hz'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('MPM (McLeod Pitch Method)'),
          200,
        );
        expect(find.text('MPM (McLeod Pitch Method)'), findsOneWidget);

        await tester.scrollUntilVisible(find.text('Schreibweise'), -200);
        await tester.ensureVisible(find.text('Schreibweise'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Schreibweise'));
        await tester.pumpAndSettle();
        expect(find.byType(NotationScreen), findsOneWidget);
        expect(find.text('C-D-E-…-H'), findsOneWidget);
      },
    );

    testWidgets('Slice E dialogs/screens show Chinese localization in zh', (
      tester,
    ) async {
      final edo12 = PredefinedTemperaments.edo12();
      await tester.pumpWidget(
        wrapLocalized(
          'zh',
          RootNoteDialog(
            initialRootNote: edo12.rootNote,
            temperament: edo12,
            onDone: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('音阶音程'), findsOneWidget);
      expect(find.text('音程比'), findsOneWidget);

      await tester.pumpWidget(
        wrapLocalized('zh', TemperamentInfoDialog(temperament: edo12)),
      );
      await tester.pumpAndSettle();
      expect(find.text('音阶各级音程（音分）'), findsOneWidget);

      await tester.pumpWidget(
        wrapLocalized(
          'zh',
          ReferenceNoteDialog(
            initialNote: const MusicalNote(base: BaseNote.a, octave: 4),
            initialFrequency: 440.0,
            onConfirm: (_, _) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('标准预设'), findsOneWidget);
      expect(find.text('第 4 八度'), findsOneWidget);

      await tester.pumpWidget(
        wrapLocalized(
          'zh',
          ModifyStretchTuningLineDialog(
            initialUnstretchedFrequency: 440.0,
            initialStretchInCents: 0.0,
            pointKey: 1,
            onConfirmed: (_, _, _) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('确认'), findsOneWidget);

      await tester.pumpWidget(
        wrapLocalized(
          'zh',
          InstrumentEditorScreen(
            initialInstrument: PredefinedInstruments.guitarStandard,
            onSaveInstrument: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('弦音预览（6 根弦）'), findsOneWidget);
      expect(find.text('还原 (♮)'), findsOneWidget);

      await tester.pumpWidget(
        wrapLocalized(
          'zh',
          StretchTuningOverviewScreen(
            selectedStretchTuningId: PredefinedStretchTunings.idNoStretch,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byTooltip('导入延展调音'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
