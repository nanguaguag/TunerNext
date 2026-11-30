import 'package:flutter/material.dart';

import '../../data/preferences/app_preferences.dart';
import '../../l10n/app_localizations.dart';

/// Full screen for selecting musical note notation and octave representation styles.
class NotationScreen extends StatefulWidget {
  const NotationScreen({super.key, required this.preferences});

  final AppPreferences preferences;

  @override
  State<NotationScreen> createState() => _NotationScreenState();
}

class _NotationScreenState extends State<NotationScreen> {
  late String _selectedNotation;
  late String _selectedOctave;

  @override
  void initState() {
    super.initState();
    _selectedNotation = widget.preferences.notationType;
    _selectedOctave = widget.preferences.octaveNotation;
  }

  void _showExplanationDialog(
    String title,
    String description,
    String sequence,
  ) {
    final l10n = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(description),
            const SizedBox(height: 12.0),
            Text(
              l10n?.scalePrefix(sequence) ?? 'Scale: $sequence',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n?.ok ?? 'OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    final notationOptions = [
      (
        'Standard (C D E)',
        l10n?.notationStandard ?? 'Standard (Regional)',
        l10n?.notationRegionalDescription ?? 'C-D-E-…-B',
        l10n?.notationStandardDesc ??
            'Regional pitch names (C, D, E, F, G, A, B/H depending on language).',
        'C - D - E - F - G - A - B/H',
      ),
      (
        'International',
        l10n?.notationInternational ?? 'International',
        l10n?.notationInternationalDescription ?? 'C-D-E-…-B',
        l10n?.notationInternationalDesc ??
            'Standard Latin pitch names with B (never H).',
        'C - D - E - F - G - A - B',
      ),
      (
        'Solfège',
        l10n?.notationSolfege ?? 'Solfège',
        l10n?.notationSolfegeDescription ?? 'Do-Re-Mi-…-Si',
        l10n?.notationSolfegeDesc ??
            'Fixed-Do syllables widely used in Romance languages and vocal ear training.',
        'Do - Re - Mi - Fa - Sol - La - Si',
      ),
      (
        'Carnatic',
        l10n?.notationCarnatic ?? 'Carnatic',
        l10n?.notationCarnaticDescription ?? 'Sa-Ri₁-Ri₂-…-Ni₂',
        l10n?.notationCarnaticDesc ??
            'Classical South Indian Swara notation system.',
        'Sa - Ri - Ga - Ma - Pa - Dha - Ni',
      ),
      (
        'Hindustani',
        l10n?.notationHindustani ?? 'Hindustani',
        l10n?.notationHindustaniDescription ?? 'Sa-Re₁-Re₂-…-Ni₂',
        l10n?.notationHindustaniDesc ??
            'Classical North Indian Swara notation with Komal and Tivra variants.',
        'Sa - Ri - Ga - Ma - Pa - Dha - Ni',
      ),
      (
        'Byzantine',
        l10n?.notationByzantine ?? 'Byzantine',
        l10n?.notationByzantineDescription ?? 'Νη-Πα-Βου-…-Ζω',
        l10n?.notationByzantineDesc ??
            'Traditional Eastern liturgical neume notation system.',
        'Ni - Pa - Vou - Gha - Dhi - Ke - Zo',
      ),
      (
        'Vietnamese',
        l10n?.notationVietnamese ?? 'Vietnamese',
        l10n?.notationVietnameseDescription ?? 'Hò-Xư-Y-…-Phan',
        l10n?.notationVietnameseDesc ??
            'Traditional Vietnamese ngũ cung note names (Hò, Xự, Xang, Xê, Cống).',
        'Hò - Xự - Xang - Xê - Cống - Líu - Ú',
      ),
    ];

    final octaveOptions = [
      (
        'Scientific',
        l10n?.octaveNotationScientific ?? 'Scientific',
        l10n?.octaveNotationScientificDescription ?? '… C¹ C² C³ C⁴ …',
        l10n?.octaveScientificDesc ??
            'Acoustic scientific pitch notation using integer octave numbers (e.g. C4 = 261.63 Hz).',
        'C0 … C4 … C8',
      ),
      (
        'Helmholtz',
        l10n?.octaveNotationHelmholtz ?? 'Helmholtz',
        l10n?.octaveNotationHelmholtzDescription ?? '… C, C c c\' …',
        l10n?.octaveHelmholtzDesc ??
            'Classical European acoustic notation using uppercase/lowercase letters with primes.',
        'C, - C - c - c\' - c\'\'',
      ),
      (
        'Helmholtz Numbered',
        l10n?.octaveNotationHelmholtzNumbered ?? 'Helmholtz numbered',
        l10n?.octaveNotationHelmholtzNumberedDescription ?? '… C₁ C c c¹ …',
        l10n?.octaveHelmholtzDesc ??
            'Helmholtz notation with numbered superscripts/subscripts.',
        'C₁ - C - c - c¹ - c²',
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n?.notationSettings ?? 'Notation System')),
      body: ListView(
        children: [
          // Section 1: Note Naming System
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              l10n?.notation ?? 'Notation',
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          for (final opt in notationOptions) ...[
            ListTile(
              leading: Icon(
                _selectedNotation == opt.$1
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                color: _selectedNotation == opt.$1
                    ? theme.colorScheme.primary
                    : null,
              ),
              title: Text(opt.$2),
              subtitle: Text(opt.$3),
              trailing: IconButton(
                icon: const Icon(Icons.info_outline, size: 22),
                tooltip: l10n?.information ?? 'Information',
                onPressed: () => _showExplanationDialog(opt.$2, opt.$4, opt.$5),
              ),
              onTap: () {
                setState(() => _selectedNotation = opt.$1);
                widget.preferences.setNotationType(opt.$1);
              },
            ),
          ],

          const Divider(height: 32),

          // Section 2: Octave Representation
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Text(
              l10n?.octaveNotation ?? 'Octave representation',
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          for (final opt in octaveOptions) ...[
            ListTile(
              leading: Icon(
                _selectedOctave == opt.$1
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                color: _selectedOctave == opt.$1
                    ? theme.colorScheme.primary
                    : null,
              ),
              title: Text(opt.$2),
              subtitle: Text(opt.$3),
              trailing: IconButton(
                icon: const Icon(Icons.info_outline, size: 22),
                tooltip: l10n?.information ?? 'Information',
                onPressed: () => _showExplanationDialog(opt.$2, opt.$4, opt.$5),
              ),
              onTap: () {
                setState(() => _selectedOctave = opt.$1);
                widget.preferences.setOctaveNotation(opt.$1);
              },
            ),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
