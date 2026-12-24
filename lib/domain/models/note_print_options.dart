// Copyright 2026 Tuner Project Authors. All rights reserved.
// Use of this source code is governed by a GNU-style license that can be
// found in the LICENSE file.

import '../../data/preferences/app_preferences.dart';
import 'musical_note.dart';

/// Available musical note notation systems.
enum NotationType {
  standard,
  international,
  solfege,
  carnatic,
  hindustani,
  byzantine,
  vietnamese,
}

/// Available octave representation formatting styles.
enum OctaveNotation { scientific, helmholtz, helmholtzNumbered }

/// Helper options for formatting musical notes according to user notation
/// and octave representation preferences.
class NotePrintOptions {
  const NotePrintOptions({
    this.notationType = NotationType.standard,
    this.octaveNotation = OctaveNotation.scientific,
    this.languageCode,
  });

  final NotationType notationType;
  final OctaveNotation octaveNotation;

  /// Active ISO 639-1 language code used for [NotationType.standard] regional
  /// note names (e.g. `de`/`cs`/`sk`/`hu`/`uk`/`pl` H/B and `ro` do-re-mi-si).
  final String? languageCode;

  /// Creates a [NotePrintOptions] instance from [AppPreferences].
  factory NotePrintOptions.fromPreferences(
    AppPreferences prefs, {
    String? languageCode,
  }) {
    final resolvedLang = normalizeLanguageCode(languageCode ?? prefs.language);
    return NotePrintOptions(
      notationType: parseNotationType(prefs.notationType),
      octaveNotation: parseOctaveNotation(prefs.octaveNotation),
      languageCode: resolvedLang,
    );
  }

  /// Normalizes a locale or language tag (`"de_DE"`, `"de-AT"`, `"DE"`) into a
  /// lowercase primary ISO 639-1 language code.
  static String? normalizeLanguageCode(String? code) {
    if (code == null) return null;
    final trimmed = code.trim();
    if (trimmed.isEmpty) return null;
    return trimmed.split(RegExp(r'[-_]')).first.toLowerCase();
  }

  static NotationType parseNotationType(String value) {
    final lower = value.toLowerCase();
    if (lower.contains('solf')) return NotationType.solfege;
    if (lower.contains('carnatic')) return NotationType.carnatic;
    if (lower.contains('hindustani')) return NotationType.hindustani;
    if (lower.contains('byzantine')) return NotationType.byzantine;
    if (lower.contains('vietnamese')) return NotationType.vietnamese;
    if (lower.contains('international')) return NotationType.international;
    return NotationType.standard;
  }

  static OctaveNotation parseOctaveNotation(String value) {
    final lower = value.toLowerCase();
    if (lower.contains('numbered')) return OctaveNotation.helmholtzNumbered;
    if (lower.contains('helmholtz')) return OctaveNotation.helmholtz;
    return OctaveNotation.scientific;
  }

  static const Map<BaseNote, String> _romanianNames = {
    BaseNote.c: 'do',
    BaseNote.d: 're',
    BaseNote.e: 'mi',
    BaseNote.f: 'fa',
    BaseNote.g: 'sol',
    BaseNote.a: 'la',
    BaseNote.b: 'si',
  };

  /// Matches Kotlin `NotationType.Standard` regional note naming across locales:
  /// - `de`, `cs`, `sk`, `hu`, `uk`: `(B, none) -> H`, exact `(B, flat) -> B`, other `B+mod -> H+mod`
  /// - `pl`: `B -> H` (retains modifier symbol, e.g. `H♭`, matching Kotlin `values-pl`)
  /// - `ro`: lowercase `do-re-mi-fa-sol-la-si`
  static String _formatStandardRegionalStem(
    BaseNote base,
    NoteModifier modifier,
    String? lang,
  ) {
    if (lang == 'ro') {
      final baseName = _romanianNames[base] ?? base.name.toUpperCase();
      return '$baseName${modifier.symbol}';
    }
    if (base == BaseNote.b &&
        (lang == 'de' ||
            lang == 'cs' ||
            lang == 'sk' ||
            lang == 'hu' ||
            lang == 'uk' ||
            lang == 'pl')) {
      if (modifier == NoteModifier.flat && lang != 'pl') {
        return 'B';
      }
      return 'H${modifier.symbol}';
    }
    return '${base.name.toUpperCase()}${modifier.symbol}';
  }

  static const Map<BaseNote, String> _solfegeNames = {
    BaseNote.c: 'Do',
    BaseNote.d: 'Re',
    BaseNote.e: 'Mi',
    BaseNote.f: 'Fa',
    BaseNote.g: 'Sol',
    BaseNote.a: 'La',
    BaseNote.b: 'Si',
  };

  static const Map<BaseNote, String> _byzantineNames = {
    BaseNote.c: 'Νη',
    BaseNote.d: 'Πα',
    BaseNote.e: 'Βου',
    BaseNote.f: 'Γα',
    BaseNote.g: 'Δι',
    BaseNote.a: 'Κε',
    BaseNote.b: 'Ζω',
  };

  static const Map<BaseNote, String> _vietnameseNames = {
    BaseNote.c: 'Hò',
    BaseNote.d: 'Xự',
    BaseNote.e: 'Xang',
    BaseNote.f: 'Xê',
    BaseNote.g: 'Cống',
    BaseNote.a: 'Líu',
    BaseNote.b: 'Ú',
  };

  static const List<String> _carnaticNames = [
    'Sa',
    'Ri₁',
    'Ri₂',
    'Ga₁',
    'Ga₂',
    'Ma₁',
    'Ma₂',
    'Pa',
    'Dha₁',
    'Dha₂',
    'Ni₁',
    'Ni₂',
  ];

  static const List<String> _hindustaniNames = [
    'Sa',
    'Re₁',
    'Re₂',
    'Ga₁',
    'Ga₂',
    'Ma₁',
    'Ma₂',
    'Pa',
    'Dha₁',
    'Dha₂',
    'Ni₁',
    'Ni₂',
  ];

  static String _toSuperscript(int n) {
    const map = {
      '0': '⁰',
      '1': '¹',
      '2': '²',
      '3': '³',
      '4': '⁴',
      '5': '⁵',
      '6': '⁶',
      '7': '⁷',
      '8': '⁸',
      '9': '⁹',
      '-': '⁻',
    };
    return n.toString().split('').map((c) => map[c] ?? c).join();
  }

  static String _toSubscript(int n) {
    const map = {
      '0': '₀',
      '1': '₁',
      '2': '₂',
      '3': '₃',
      '4': '₄',
      '5': '₅',
      '6': '₆',
      '7': '₇',
      '8': '₈',
      '9': '₉',
      '-': '₋',
    };
    return n.toString().split('').map((c) => map[c] ?? c).join();
  }

  /// Formats [note] into a localized representation according to [notationType]
  /// and [octaveNotation].
  String formatNote(
    MusicalNote note, {
    bool withOctave = true,
    bool preferFlat = false,
    bool preserveSpelling = false,
  }) {
    // Generic EDO notes carry their fractional-semitone distinction in a
    // trailing offset such as "G#1 -50¢". Retain that suffix after applying
    // notation preferences, or neighboring scale degrees collapse to the same
    // label in pitch-history axes.
    final microtonalOffset = RegExp(
      r' ([+-]\d+¢)$',
    ).firstMatch(note.customName ?? '')?.group(1);
    String withOffset(String value) =>
        microtonalOffset == null ? value : '$value $microtonalOffset';

    // 1. Resolve effective note base, modifier, and octave taking preferFlat into account
    BaseNote effectiveBase = note.base;
    NoteModifier effectiveModifier = note.modifier;
    bool usedEnharmonic = false;

    final isSharpSide =
        note.modifier.semitoneOffset > 0 ||
        (note.modifier.semitoneOffset == 0 && note.modifier.arrowOffset > 0);
    final isFlatSide =
        note.modifier.semitoneOffset < 0 ||
        (note.modifier.semitoneOffset == 0 && note.modifier.arrowOffset < 0);

    if (!preserveSpelling &&
        preferFlat &&
        isSharpSide &&
        note.enharmonicBase != null) {
      effectiveBase = note.enharmonicBase!;
      effectiveModifier = note.enharmonicModifier ?? NoteModifier.flat;
      usedEnharmonic = true;
    } else if (!preserveSpelling &&
        !preferFlat &&
        isFlatSide &&
        note.enharmonicBase != null) {
      effectiveBase = note.enharmonicBase!;
      effectiveModifier = note.enharmonicModifier ?? NoteModifier.sharp;
      usedEnharmonic = true;
    }

    // 2. Resolve stem name according to notation type
    String stem;
    switch (notationType) {
      case NotationType.carnatic:
        final semitone = (note.midiNumber % 12 + 12) % 12;
        stem = _carnaticNames[semitone];
        break;
      case NotationType.hindustani:
        final semitone = (note.midiNumber % 12 + 12) % 12;
        stem = _hindustaniNames[semitone];
        break;
      case NotationType.solfege:
        stem =
            '${_solfegeNames[effectiveBase] ?? effectiveBase.name.toUpperCase()}${effectiveModifier.symbol}';
        break;
      case NotationType.byzantine:
        stem =
            '${_byzantineNames[effectiveBase] ?? effectiveBase.name.toUpperCase()}${effectiveModifier.symbol}';
        break;
      case NotationType.vietnamese:
        stem =
            '${_vietnameseNames[effectiveBase] ?? effectiveBase.name.toUpperCase()}${effectiveModifier.symbol}';
        break;
      case NotationType.standard:
        stem = _formatStandardRegionalStem(
          effectiveBase,
          effectiveModifier,
          normalizeLanguageCode(languageCode),
        );
        break;
      case NotationType.international:
        stem = '${effectiveBase.name.toUpperCase()}${effectiveModifier.symbol}';
        break;
    }

    if (!withOctave) {
      return withOffset(stem);
    }

    // 3. Resolve octave formatting
    final octave = usedEnharmonic
        ? note.effectiveEnharmonicOctave
        : note.effectiveOctave;

    switch (octaveNotation) {
      case OctaveNotation.scientific:
        return withOffset('$stem$octave');

      case OctaveNotation.helmholtz:
        final baseStr = octave >= 3 ? stem.toLowerCase() : stem;
        if (octave <= -1) {
          final sub = _toSubscript(-octave + 2);
          return withOffset('$baseStr$sub');
        } else if (octave == 0) {
          return withOffset('$baseStr,,');
        } else if (octave == 1) {
          return withOffset('$baseStr,');
        } else if (octave == 2 || octave == 3) {
          return withOffset(baseStr);
        } else if (octave == 4) {
          return withOffset("$baseStr'");
        } else if (octave == 5) {
          return withOffset("$baseStr''");
        } else {
          // octave >= 6
          final sup = _toSuperscript(octave - 3);
          return withOffset('$baseStr$sup');
        }

      case OctaveNotation.helmholtzNumbered:
        final baseStr = octave >= 3 ? stem.toLowerCase() : stem;
        if (octave == 2 || octave == 3) {
          return withOffset(baseStr);
        } else if (octave <= 1) {
          final sub = _toSubscript(-octave + 2);
          return withOffset('$baseStr$sub');
        } else {
          // octave >= 4
          final sup = _toSuperscript(octave - 3);
          return withOffset('$baseStr$sup');
        }
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NotePrintOptions &&
          runtimeType == other.runtimeType &&
          notationType == other.notationType &&
          octaveNotation == other.octaveNotation &&
          normalizeLanguageCode(languageCode) ==
              normalizeLanguageCode(other.languageCode);

  @override
  int get hashCode =>
      notationType.hashCode ^
      octaveNotation.hashCode ^
      normalizeLanguageCode(languageCode).hashCode;
}

extension MusicalNotePrintExtension on MusicalNote {
  String format(
    NotePrintOptions options, {
    bool withOctave = true,
    bool preferFlat = false,
  }) {
    return options.formatNote(
      this,
      withOctave: withOctave,
      preferFlat: preferFlat,
    );
  }
}
