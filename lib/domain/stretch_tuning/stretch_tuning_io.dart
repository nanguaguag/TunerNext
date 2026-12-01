import '../models/musical_note.dart';
import '../temperaments/predefined_temperament.dart';
import '../tuning/frequency_to_note_converter.dart';
import 'stretch_tuning.dart';

/// File validation status for imported stretch tuning lists.
enum StretchTuningFileCheck { ok, empty, invalid }

/// Result of parsing a stretch tuning export string or file.
class StretchTuningParseResult {
  const StretchTuningParseResult({
    required this.status,
    required this.stretchTunings,
    this.errors = const [],
  });

  final StretchTuningFileCheck status;
  final List<StretchTuning> stretchTunings;
  final List<String> errors;

  bool get isOk => status == StretchTuningFileCheck.ok;
  bool get isEmpty => status == StretchTuningFileCheck.empty;
  bool get isInvalid => status == StretchTuningFileCheck.invalid;
}

/// Serializer and parser for stretch tuning import/export files.
///
/// Compatible with Kotlin `de.moekadu.tuner.stretchtuning.StretchTuningIO`.
class StretchTuningIO {
  StretchTuningIO._();

  static const String _versionKey = 'version';
  static const String _stableIdKey = 'stableId';

  /// Serializes a list of [StretchTuning] curves into the standard `.st` text format.
  static String stretchTuningsToString(
    List<StretchTuning> stretchTunings, {
    String version = '2.0.0',
    bool includeStableId = false,
  }) {
    final buffer = StringBuffer();
    buffer.writeln('# $_versionKey=$version');
    for (final st in stretchTunings) {
      buffer.writeln();
      buffer.writeln('# ${st.name.replaceAll('\n', ' ')}');
      buffer.writeln('# ${st.description.replaceAll('\n', ' ')}');
      if (includeStableId && st.stableId != StretchTuning.noStableId) {
        buffer.writeln('# $_stableIdKey=${st.stableId}');
      }
      for (var i = 0; i < st.size; i++) {
        buffer.writeln(
          '${st.unstretchedFrequencies[i].toStringAsFixed(4)} '
          '${st.stretchInCents[i].toStringAsFixed(4)}',
        );
      }
    }
    return buffer.toString();
  }

  /// Parses multi-curve or single-line stretch tuning text files.
  static StretchTuningParseResult parseStretchTunings(String content) {
    final sanitized = content.startsWith('\uFEFF')
        ? content.substring(1)
        : content;
    if (sanitized.trim().isEmpty) {
      return const StretchTuningParseResult(
        status: StretchTuningFileCheck.empty,
        stretchTunings: [],
      );
    }

    final lines = sanitized.split(RegExp(r'\r?\n'));
    final collected = <StretchTuning>[];
    final errors = <String>[];

    var state = _ReaderState.searchVersion;
    String? name;
    String? description;
    int? stableId;
    final freqs = <double>[];
    final cents = <double>[];

    void finalizeSection() {
      if (freqs.isEmpty) return;
      collected.add(
        StretchTuning(
          name: name ?? '',
          description: description ?? '',
          unstretchedFrequencies: freqs,
          stretchInCents: cents,
          stableId: stableId ?? StretchTuning.noStableId,
        ),
      );
      name = null;
      description = null;
      stableId = null;
      freqs.clear();
      cents.clear();
      state = _ReaderState.searchName;
    }

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      final trimmed = line.trim();
      var consumed = false;

      // 1. Numeric "freq cents" line
      final data = _parseDataLine(trimmed);
      if (data != null) {
        freqs.add(data.$1);
        cents.add(data.$2);
        state = _ReaderState.searchData;
        consumed = true;
      }

      // 2. Section delimiter (blank line after data)
      if (!consumed && freqs.isNotEmpty && trimmed.isEmpty) {
        finalizeSection();
        consumed = true;
      }

      // 3. Comment / metadata lines (# version=..., # stableId=..., # name, # description)
      if (!consumed && trimmed.startsWith('#')) {
        final commentKV = _parseCommentKeyValue(trimmed);
        if (commentKV != null) {
          if (commentKV.$1 == _versionKey &&
              state == _ReaderState.searchVersion) {
            state = _ReaderState.searchName;
            consumed = true;
          } else if (commentKV.$1 == _stableIdKey) {
            stableId = int.tryParse(commentKV.$2);
            consumed = true;
          }
        }

        if (!consumed &&
            (state == _ReaderState.searchVersion ||
                state == _ReaderState.searchName)) {
          final parsed = _parseCommentText(trimmed);
          if (parsed != null) {
            name = parsed;
            state = _ReaderState.searchDescription;
            consumed = true;
          }
        }

        if (!consumed && state == _ReaderState.searchDescription) {
          description = _parseCommentText(trimmed) ?? '';
          state = _ReaderState.searchData;
          consumed = true;
        }

        // Ignore extra comments gracefully once header fields are populated
        if (!consumed) {
          consumed = true;
        }
      }

      // 4. Skip blank lines before data starts
      if (!consumed && trimmed.isEmpty && freqs.isEmpty) {
        consumed = true;
      }

      // 5. Try single-line simple format ("Grand Piano: A0 -3.4 -2.1 0.0 ...")
      if (!consumed && freqs.isEmpty) {
        final simple = _parseSingleLineSimpleFormat(trimmed);
        if (simple != null) {
          collected.add(simple);
          name = null;
          description = null;
          stableId = null;
          state = _ReaderState.searchName;
          consumed = true;
        }
      }

      if (!consumed) {
        errors.add('Line ${i + 1}: Invalid stretch tuning line "$trimmed".');
        return StretchTuningParseResult(
          status: StretchTuningFileCheck.invalid,
          stretchTunings: const [],
          errors: errors,
        );
      }
    }

    finalizeSection();

    if (collected.isEmpty) {
      return const StretchTuningParseResult(
        status: StretchTuningFileCheck.empty,
        stretchTunings: [],
      );
    }

    for (final tuning in collected) {
      if (!tuning.isValid) {
        return StretchTuningParseResult(
          status: StretchTuningFileCheck.invalid,
          stretchTunings: const [],
          errors: ['Invalid or non-monotonic stretch tuning: ${tuning.name}'],
        );
      }
    }

    return StretchTuningParseResult(
      status: StretchTuningFileCheck.ok,
      stretchTunings: List<StretchTuning>.unmodifiable(collected),
    );
  }

  static (String, String)? _parseCommentKeyValue(String trimmed) {
    if (!trimmed.startsWith('#')) return null;
    final body = trimmed.substring(1).trim();
    final idx = body.indexOf('=');
    if (idx <= 0) return null;
    return (body.substring(0, idx).trim(), body.substring(idx + 1).trim());
  }

  static String? _parseCommentText(String trimmed) {
    if (!trimmed.startsWith('#')) return null;
    final text = trimmed.substring(1).trim();
    return text.isEmpty ? null : text;
  }

  static (double, double)? _parseDataLine(String trimmed) {
    if (trimmed.isEmpty || trimmed.startsWith('#')) return null;
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length < 2) return null;
    final freq = double.tryParse(parts[0].replaceAll(',', '.'));
    final stretch = double.tryParse(parts[1].replaceAll(',', '.'));
    if (freq == null ||
        stretch == null ||
        !freq.isFinite ||
        !stretch.isFinite ||
        freq <= 0.0) {
      return null;
    }
    return (freq, stretch);
  }

  static StretchTuning? _parseSingleLineSimpleFormat(String line) {
    final colonIdx = line.indexOf(':');
    if (colonIdx <= 0) return null;
    final name = line.substring(0, colonIdx).trim();
    final rest = line.substring(colonIdx + 1).trim();
    final tokens = rest.split(RegExp(r'\s+'));
    if (tokens.length < 2) return null;

    final startNote = _parseSimpleNote(tokens[0]);
    if (startNote == null) return null;

    final converter = FrequencyToNoteConverter(
      temperament: PredefinedTemperaments.edo12(),
    );
    final idx0 = converter.getNoteIndex(startNote);
    if (idx0 == null) return null;

    final freqs = <double>[];
    final cents = <double>[];
    for (var i = 1; i < tokens.length; i++) {
      final centVal = double.tryParse(tokens[i].replaceAll(',', '.'));
      if (centVal == null || !centVal.isFinite) return null;
      freqs.add(converter.scaleFrequencies[idx0 + i - 1]);
      cents.add(centVal);
    }

    final result = StretchTuning(
      name: name,
      description: '',
      unstretchedFrequencies: freqs,
      stretchInCents: cents,
    );
    return result.isValid ? result : null;
  }

  static MusicalNote? _parseSimpleNote(String token) {
    if (token.isEmpty) return null;
    final base = switch (token[0].toUpperCase()) {
      'C' => BaseNote.c,
      'D' => BaseNote.d,
      'E' => BaseNote.e,
      'F' => BaseNote.f,
      'G' => BaseNote.g,
      'A' => BaseNote.a,
      'B' => BaseNote.b,
      _ => null,
    };
    if (base == null) return null;

    var rest = token.substring(1);
    var modifier = NoteModifier.none;
    if (rest.startsWith('#') || rest.startsWith('♯')) {
      modifier = NoteModifier.sharp;
      rest = rest.substring(1);
    } else if (rest.startsWith('b') || rest.startsWith('♭')) {
      modifier = NoteModifier.flat;
      rest = rest.substring(1);
    }

    final octMatch = RegExp(r'^(\d+)').firstMatch(rest);
    final octave = octMatch != null
        ? (int.tryParse(octMatch.group(1)!) ?? 0)
        : 0;
    return MusicalNote(base: base, modifier: modifier, octave: octave);
  }
}

enum _ReaderState { searchVersion, searchName, searchDescription, searchData }
