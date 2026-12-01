import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../domain/models/musical_note.dart';
import '../../domain/models/note_print_options.dart';
import '../../domain/temperaments/temperament.dart';
import '../../domain/tuning/frequency_to_note_converter.dart';
import '../../l10n/app_localizations.dart';

/// Modal dialog for configuring the reference musical note and reference frequency standard.
///
/// 1:1 parity with Kotlin `de.moekadu.tuner.ui.preferences.ReferenceNoteDialog`.
class ReferenceNoteDialog extends StatefulWidget {
  const ReferenceNoteDialog({
    super.key,
    required this.initialNote,
    required this.initialFrequency,
    this.detectedFrequency,
    this.detectedFrequencyListenable,
    this.preferFlat = false,
    this.notePrintOptions = const NotePrintOptions(),
    this.temperament,
    required this.onConfirm,
    this.onDismiss,
    this.asPage = false,
  });

  /// Currently configured reference note.
  final MusicalNote initialNote;

  /// Currently configured reference frequency in Hz.
  final double initialFrequency;

  /// Snapshot of live frequency detected by the acoustic isolate (optional).
  final double? detectedFrequency;

  /// Optional reactive live frequency notifier updating while dialog stays open.
  final ValueListenable<double?>? detectedFrequencyListenable;

  /// Active sharp/flat display preference.
  final bool preferFlat;

  /// Active notation display preferences.
  final NotePrintOptions notePrintOptions;

  /// Active scale used to populate the selectable reference notes.
  final Temperament? temperament;

  /// Whether to render as a full-screen page instead of a modal dialog.
  final bool asPage;

  /// Callback when confirmed with the modified reference note and frequency.
  final void Function(MusicalNote note, double frequency) onConfirm;

  /// Callback when cancelled or dismissed.
  final VoidCallback? onDismiss;

  @override
  State<ReferenceNoteDialog> createState() => _ReferenceNoteDialogState();
}

class _ReferenceNoteDialogState extends State<ReferenceNoteDialog> {
  late MusicalNote _selectedNote;
  late TextEditingController _frequencyController;
  late int _selectedOctave;
  FrequencyToNoteConverter? _converter;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _selectedNote = widget.initialNote;
    if (widget.temperament != null) {
      _converter = FrequencyToNoteConverter(
        referenceNote: widget.initialNote,
        referenceFrequency: widget.initialFrequency,
        temperament: widget.temperament,
      );
      if (_converter!.getNoteIndex(_selectedNote) == null) {
        _selectedNote = _converter!.frequencyToNote(widget.initialFrequency);
      }
    }
    _selectedOctave = _selectedNote.effectiveOctave;
    _frequencyController = TextEditingController(
      text: widget.initialFrequency.toString(),
    );
  }

  @override
  void dispose() {
    _frequencyController.dispose();
    super.dispose();
  }

  List<MusicalNote> _notesForOctave(int octave) {
    final converter = _converter;
    if (converter != null) {
      return [
        for (
          var index = converter.scaleFrequencies.indexStart;
          index < converter.scaleFrequencies.indexEnd;
          index++
        )
          if (converter
                  .getNoteOfIndex(index, preferSharp: !widget.preferFlat)
                  .effectiveOctave ==
              octave)
            converter.getNoteOfIndex(index, preferSharp: !widget.preferFlat),
      ];
    }
    final cMidi = (octave + 1) * 12;
    return List<MusicalNote>.generate(
      12,
      (i) => MusicalNote.fromMidiNumber(
        cMidi + i,
        preferSharp: !widget.preferFlat,
      ),
    );
  }

  List<int> _octaveItems() {
    final converter = _converter;
    final octaves = converter == null
        ? <int>{0, 1, 2, 3, 4, 5, 6, 7, 8, _selectedOctave}
        : <int>{
            _selectedOctave,
            for (
              var index = converter.scaleFrequencies.indexStart;
              index < converter.scaleFrequencies.indexEnd;
              index++
            )
              converter.getNoteOfIndex(index).effectiveOctave,
          };
    final list = octaves.toList()..sort();
    return list;
  }

  void _validateAndSubmit() {
    final text = _frequencyController.text.trim();
    final freq = double.tryParse(text);

    final l10n = AppLocalizations.of(context);
    if (freq == null) {
      setState(() {
        _errorMessage = l10n?.invalidNumberFormat ?? 'Invalid number format';
      });
      return;
    }

    if (freq <= 0.0 || !freq.isFinite) {
      setState(() {
        _errorMessage =
            l10n?.frequencyMustBeGreaterThanZero ??
            'Frequency must be greater than zero';
      });
      return;
    }

    widget.onConfirm(_selectedNote, freq);
    Navigator.of(context, rootNavigator: !widget.asPage).pop();
  }

  void _setToDefault() {
    setState(() {
      _selectedNote = const MusicalNote(base: BaseNote.a, octave: 4);
      if (_converter != null) {
        _selectedNote = _converter!.frequencyToNote(440.0);
      }
      _selectedOctave = _selectedNote.effectiveOctave;
      _frequencyController.text = '440.0';
      _errorMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final chromaticNotes = _notesForOctave(_selectedOctave);
    final selectedNoteLabel = widget.notePrintOptions.formatNote(
      _selectedNote,
      preferFlat: widget.preferFlat,
    );

    final bodyContent = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Reference notes from the active scale and its available octaves.
        Row(
          children: [
            Expanded(
              child: Text(
                '${l10n?.referenceNote ?? 'Reference Note'}: $selectedNoteLabel',
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 8),
            DropdownButton<int>(
              value: _selectedOctave,
              isDense: true,
              underline: const SizedBox.shrink(),
              items: _octaveItems().map((oct) {
                return DropdownMenuItem<int>(
                  value: oct,
                  child: Text(l10n?.octaveNumber(oct) ?? 'Octave $oct'),
                );
              }).toList(),
              onChanged: (newOctave) {
                if (newOctave != null) {
                  setState(() {
                    _selectedOctave = newOctave;
                    final candidates = _notesForOctave(newOctave);
                    if (candidates.isNotEmpty) {
                      _selectedNote = candidates.firstWhere(
                        (note) =>
                            note.matches(_selectedNote, ignoreOctave: true),
                        orElse: () => candidates.first,
                      );
                    }
                  });
                }
              },
            ),
          ],
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 4,
          runSpacing: 4,
          children: chromaticNotes.map((note) {
            final isSelected = _selectedNote.matches(note);
            final chipLabel = widget.notePrintOptions.formatNote(
              note,
              withOctave: false,
              preferFlat: widget.preferFlat,
            );
            return ChoiceChip(
              label: Text(chipLabel),
              selected: isSelected,
              visualDensity: VisualDensity.compact,
              onSelected: (selected) {
                if (selected) {
                  setState(() {
                    _selectedNote = note;
                  });
                }
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 10),

        // 2. Frequency Text Input
        TextField(
          controller: _frequencyController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: l10n?.frequency ?? 'Frequency',
            suffixText: 'Hz',
            isDense: true,
            border: const OutlineInputBorder(),
            errorText: _errorMessage,
          ),
          onChanged: (_) {
            if (_errorMessage != null) {
              setState(() {
                _errorMessage = null;
              });
            }
          },
        ),
        const SizedBox(height: 8),

        // 3. Live Microphone Frequency Quick Fill
        _buildLiveFrequencyButton(context, theme, l10n),

        // 4. Historical and Standard Presets
        Text(
          l10n?.standardPresets ?? 'Standard Presets',
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.outline,
          ),
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            _buildPresetButton(
              440.0,
              l10n?.preset440Concert ?? '440 Hz (Concert)',
            ),
            _buildPresetButton(
              442.0,
              l10n?.preset442Symphony ?? '442 Hz (Symphony)',
            ),
            _buildPresetButton(
              415.0,
              l10n?.preset415Baroque ?? '415 Hz (Baroque)',
            ),
            _buildPresetButton(432.0, l10n?.preset432Verdi ?? '432 Hz (Verdi)'),
          ],
        ),
        const SizedBox(height: 8),

        // 5. Set to default button
        OutlinedButton.icon(
          icon: const Icon(Icons.restore, size: 16),
          style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact),
          label: Text(l10n?.useDefault ?? 'Set to Default (A4 = 440 Hz)'),
          onPressed: _setToDefault,
        ),
      ],
    );

    if (widget.asPage) {
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n?.referenceFrequency ?? 'Reference Pitch'),
          actions: [
            TextButton(
              onPressed: _validateAndSubmit,
              child: Text(l10n?.done ?? 'Done'),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: bodyContent,
        ),
      );
    }

    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.tune),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n?.referenceFrequency ?? 'Reference Pitch',
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(child: bodyContent),
      actions: [
        TextButton(
          onPressed: () {
            widget.onDismiss?.call();
            Navigator.of(context, rootNavigator: true).pop();
          },
          child: Text(l10n?.dismiss ?? 'Cancel'),
        ),
        FilledButton(
          onPressed: _validateAndSubmit,
          child: Text(l10n?.done ?? 'Done'),
        ),
      ],
    );
  }

  Widget _buildLiveFrequencyButton(
    BuildContext context,
    ThemeData theme,
    AppLocalizations? l10n,
  ) {
    Widget buildFor(double? liveFreq) {
      final hasLive = liveFreq != null && liveFreq.isFinite && liveFreq > 20.0;
      final prefix = l10n?.detectFrequency ?? 'Use Detected Pitch';
      final valueText = hasLive ? '${liveFreq.toStringAsFixed(2)} Hz' : '-- Hz';
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: SizedBox(
          width: double.infinity,
          height: 36,
          child: OutlinedButton.icon(
            key: const ValueKey('reference_detected_pitch_button'),
            icon: Icon(hasLive ? Icons.mic : Icons.mic_none, size: 16),
            label: Text(
              '$prefix: $valueText',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            style: OutlinedButton.styleFrom(
              visualDensity: VisualDensity.compact,
              foregroundColor: hasLive
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
            ),
            onPressed: hasLive
                ? () {
                    setState(() {
                      _frequencyController.text = liveFreq.toStringAsFixed(2);
                      _errorMessage = null;
                    });
                  }
                : null,
          ),
        ),
      );
    }

    final listenable = widget.detectedFrequencyListenable;
    if (listenable != null) {
      return ValueListenableBuilder<double?>(
        valueListenable: listenable,
        builder: (_, value, _) => buildFor(value ?? widget.detectedFrequency),
      );
    }
    return buildFor(widget.detectedFrequency);
  }

  Widget _buildPresetButton(double freq, String label) {
    return ActionChip(
      label: Text(label, style: const TextStyle(fontSize: 11)),
      onPressed: () {
        setState(() {
          _frequencyController.text = freq.toStringAsFixed(1);
          _errorMessage = null;
        });
      },
    );
  }
}
