import 'package:flutter/material.dart';

import '../../core/platform/platform_capabilities.dart';
import '../../data/preferences/app_preferences.dart';
import '../../domain/models/dsp_enums.dart';
import '../../l10n/app_localizations.dart';

/// Modal dialog (or full-screen page when [asPage] is true) for selecting pitch detection algorithm.
class PitchAlgorithmDialog extends StatelessWidget {
  const PitchAlgorithmDialog({
    super.key,
    required this.selectedAlgorithm,
    required this.onSelected,
    this.asPage = false,
  });

  final PitchAlgorithm selectedAlgorithm;
  final ValueChanged<PitchAlgorithm> onSelected;
  final bool asPage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = l10n?.pitchAlgorithm ?? 'Pitch Algorithm';
    final options = [
      _buildOption(
        context,
        algorithm: PitchAlgorithm.mpm,
        name: l10n?.pitchAlgoMpm ?? 'MPM (McLeod Pitch Method)',
        desc:
            l10n?.algorithmMpmDesc ??
            'High precision, robust octave-jump suppression for strings.',
      ),
      _buildOption(
        context,
        algorithm: PitchAlgorithm.twm,
        name: l10n?.pitchAlgoTwm ?? 'TWM (Two-Way Mismatch)',
        desc:
            l10n?.algorithmTwmDesc ??
            'Harmonic spectral matching for rich/inharmonic overtones.',
      ),
      _buildOption(
        context,
        algorithm: PitchAlgorithm.classic,
        name: l10n?.pitchAlgoClassic ?? 'Classic (Autocorrelation + Vocoder)',
        desc:
            l10n?.algorithmClassicDesc ??
            'FFT-based autocorrelation with parabolic peak fitting.',
      ),
      _buildOption(
        context,
        algorithm: PitchAlgorithm.hybridJacobsen,
        name:
            l10n?.pitchAlgoHybrid ??
            'Hybrid Jacobsen (Phase Vocoder + Jacobsen)',
        desc:
            l10n?.algorithmJacobsenDesc ??
            'Enhanced complex 3-bin phase vocoder interpolation.',
      ),
      _buildOption(
        context,
        algorithm: PitchAlgorithm.pyin,
        name: l10n?.pitchAlgoPyin ?? 'pYIN (Probabilistic Continuity Tracking)',
        desc:
            l10n?.algorithmPyinDesc ??
            'Viterbi path candidate tracking over time frames.',
      ),
    ];

    if (asPage) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: ListView(children: options),
      );
    }

    return SimpleDialog(title: Text(title), children: options);
  }

  Widget _buildOption(
    BuildContext context, {
    required PitchAlgorithm algorithm,
    required String name,
    required String desc,
  }) {
    final isSelected = algorithm == selectedAlgorithm;
    final theme = Theme.of(context);

    return ListTile(
      leading: isSelected
          ? Icon(Icons.check_circle, color: theme.colorScheme.primary)
          : const Icon(Icons.radio_button_unchecked),
      title: Text(
        name,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      subtitle: Text(desc, style: const TextStyle(fontSize: 12)),
      onTap: () {
        onSelected(algorithm);
        Navigator.of(context).pop();
      },
    );
  }
}

/// Modal dialog (or full-screen page when [asPage] is true) for acoustic weighting curves (A, C, None).
class AcousticWeightingDialog extends StatelessWidget {
  const AcousticWeightingDialog({
    super.key,
    required this.selectedMode,
    required this.onSelected,
    this.asPage = false,
  });

  final AcousticWeightingMode selectedMode;
  final ValueChanged<AcousticWeightingMode> onSelected;
  final bool asPage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = l10n?.acousticWeighting ?? 'Acoustic Weighting';
    final options = [
      _buildOption(
        context,
        mode: AcousticWeightingMode.none,
        name: l10n?.weightingNone ?? 'Flat / None (Z-weighting)',
        desc: l10n?.weightingNoneDesc ?? 'Unweighted flat frequency response.',
      ),
      _buildOption(
        context,
        mode: AcousticWeightingMode.aWeighting,
        name: l10n?.acousticWeightingA ?? 'A-Weighting (IEC 61672-1)',
        desc:
            l10n?.acousticWeightingADescription ??
            'Human ear equal-loudness curve; cuts sub-bass rumble.',
      ),
      _buildOption(
        context,
        mode: AcousticWeightingMode.cWeighting,
        name: l10n?.acousticWeightingC ?? 'C-Weighting',
        desc:
            l10n?.acousticWeightingCDescription ??
            'Flatter curve retaining bass for high-SPL musical signals.',
      ),
    ];

    if (asPage) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: ListView(children: options),
      );
    }

    return SimpleDialog(title: Text(title), children: options);
  }

  Widget _buildOption(
    BuildContext context, {
    required AcousticWeightingMode mode,
    required String name,
    required String desc,
  }) {
    final isSelected = mode == selectedMode;
    final theme = Theme.of(context);

    return ListTile(
      leading: isSelected
          ? Icon(Icons.check_circle, color: theme.colorScheme.primary)
          : const Icon(Icons.radio_button_unchecked),
      title: Text(
        name,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      subtitle: Text(desc, style: const TextStyle(fontSize: 12)),
      onTap: () {
        onSelected(mode);
        Navigator.of(context).pop();
      },
    );
  }
}

/// Modal dialog (or full-screen page when [asPage] is true) for FFT windowing functions.
class WindowingFunctionDialog extends StatelessWidget {
  const WindowingFunctionDialog({
    super.key,
    required this.selectedWindowing,
    required this.onSelected,
    this.asPage = false,
  });

  final WindowingFunction selectedWindowing;
  final ValueChanged<WindowingFunction> onSelected;
  final bool asPage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = l10n?.windowingFunction ?? 'Windowing Function';
    final options = [
      _buildOption(
        context,
        func: WindowingFunction.hanning,
        name: l10n?.windowHann ?? 'Hann window',
        desc:
            l10n?.windowingHanningDesc ??
            'Smooth cosine taper with -31 dB side-lobe suppression.',
      ),
      _buildOption(
        context,
        func: WindowingFunction.hamming,
        name: l10n?.windowHamming ?? 'Hamming window',
        desc:
            l10n?.windowingHammingDesc ??
            'Optimized cosine window with -42 dB first side lobe.',
      ),
      _buildOption(
        context,
        func: WindowingFunction.tophat,
        name: l10n?.noWindow ?? 'No windowing function',
        desc:
            l10n?.windowingTophatDesc ??
            'Narrowest main lobe, no edge tapering.',
      ),
    ];

    if (asPage) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: ListView(children: options),
      );
    }

    return SimpleDialog(title: Text(title), children: options);
  }

  Widget _buildOption(
    BuildContext context, {
    required WindowingFunction func,
    required String name,
    required String desc,
  }) {
    final isSelected = func == selectedWindowing;
    final theme = Theme.of(context);

    return ListTile(
      leading: isSelected
          ? Icon(Icons.check_circle, color: theme.colorScheme.primary)
          : const Icon(Icons.radio_button_unchecked),
      title: Text(
        name,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      subtitle: Text(desc, style: const TextStyle(fontSize: 12)),
      onTap: () {
        onSelected(func);
        Navigator.of(context).pop();
      },
    );
  }
}

/// Modal dialog (or full-screen page when [asPage] is true) for selecting theme mode,
/// pure black OLED dark background, and system dynamic colors.
class AppearanceDialog extends StatefulWidget {
  const AppearanceDialog({
    super.key,
    required this.selectedMode,
    required this.onSelected,
    this.pureBlack = false,
    this.useSystemColor = true,
    this.onPureBlackChanged,
    this.onUseSystemColorChanged,
    this.asPage = false,
  });

  final ThemeMode selectedMode;
  final ValueChanged<ThemeMode> onSelected;
  final bool pureBlack;
  final bool useSystemColor;
  final ValueChanged<bool>? onPureBlackChanged;
  final ValueChanged<bool>? onUseSystemColorChanged;
  final bool asPage;

  @override
  State<AppearanceDialog> createState() => _AppearanceDialogState();
}

class _AppearanceDialogState extends State<AppearanceDialog> {
  late ThemeMode _mode;
  late bool _pureBlack;
  late bool _useSystemColor;

  @override
  void initState() {
    super.initState();
    _mode = widget.selectedMode;
    _pureBlack = widget.pureBlack;
    _useSystemColor = widget.useSystemColor;
  }

  Widget _buildBody(ThemeData theme, AppLocalizations? l10n) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildModeOption(
          theme,
          mode: ThemeMode.system,
          name: l10n?.systemAppearanceShort ?? 'System Default',
          icon: Icons.brightness_auto,
        ),
        _buildModeOption(
          theme,
          mode: ThemeMode.light,
          name: l10n?.lightAppearanceShort ?? 'Light',
          icon: Icons.light_mode,
        ),
        _buildModeOption(
          theme,
          mode: ThemeMode.dark,
          name: l10n?.darkAppearanceShort ?? 'Dark',
          icon: Icons.dark_mode,
        ),
        const Divider(),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          value: _pureBlack,
          title: Text(l10n?.blackNightMode ?? 'Black background in dark mode'),
          onChanged: (v) {
            if (v == null) return;
            setState(() => _pureBlack = v);
            widget.onPureBlackChanged?.call(v);
          },
        ),
        if (PlatformCapabilities.supportsSystemAccentColor)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: _useSystemColor,
            title: Text(
              l10n?.systemColorAccents ?? 'Color accents from system',
            ),
            onChanged: (v) {
              if (v == null) return;
              setState(() => _useSystemColor = v);
              widget.onUseSystemColorChanged?.call(v);
            },
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final title = l10n?.appearance ?? 'Theme';

    if (widget.asPage) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: _buildBody(theme, l10n),
        ),
      );
    }

    return AlertDialog(
      icon: const Icon(Icons.palette_outlined),
      title: Text(title),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(child: _buildBody(theme, l10n)),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n?.done ?? 'Done'),
        ),
      ],
    );
  }

  Widget _buildModeOption(
    ThemeData theme, {
    required ThemeMode mode,
    required String name,
    required IconData icon,
  }) {
    final isSelected = mode == _mode;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: isSelected
          ? Icon(Icons.check_circle, color: theme.colorScheme.primary)
          : Icon(icon),
      title: Text(
        name,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      onTap: () {
        setState(() => _mode = mode);
        widget.onSelected(mode);
      },
    );
  }
}

/// Dialog/page for enabling and reordering Scientific Tuner sections.
class ScientificSectionsDialog extends StatefulWidget {
  const ScientificSectionsDialog({
    super.key,
    required this.scientificSectionOrder,
    required this.enabledScientificSections,
    this.onScientificSectionOrderChanged,
    this.onScientificSectionEnabledChanged,
    this.asPage = false,
  });

  final List<ScientificSection> scientificSectionOrder;
  final Set<ScientificSection> enabledScientificSections;
  final ValueChanged<List<ScientificSection>>? onScientificSectionOrderChanged;
  final void Function(ScientificSection section, bool enabled)?
  onScientificSectionEnabledChanged;
  final bool asPage;

  @override
  State<ScientificSectionsDialog> createState() =>
      _ScientificSectionsDialogState();
}

class _ScientificSectionsDialogState extends State<ScientificSectionsDialog> {
  late List<ScientificSection> _sectionOrder;
  late Set<ScientificSection> _enabledSections;

  @override
  void initState() {
    super.initState();
    _sectionOrder = List<ScientificSection>.from(widget.scientificSectionOrder);
    for (final s in ScientificSection.values) {
      if (!_sectionOrder.contains(s)) {
        _sectionOrder.add(s);
      }
    }
    _enabledSections = Set<ScientificSection>.from(
      widget.enabledScientificSections,
    );
  }

  String _sectionLabel(ScientificSection section, AppLocalizations? l10n) {
    return switch (section) {
      ScientificSection.spectrum =>
        l10n?.scientificSectionSpectrum ?? 'Frequency Spectrum (FFT)',
      ScientificSection.autocorrelation =>
        l10n?.scientificSectionAutocorrelation ??
            'Autocorrelation / Oscilloscope',
      ScientificSection.pitchHistory =>
        l10n?.scientificSectionPitchHistory ?? 'Pitch History',
      ScientificSection.noteStaff =>
        l10n?.scientificSectionNoteStaff ?? 'Musical Staff',
    };
  }

  IconData _sectionIcon(ScientificSection section) {
    return switch (section) {
      ScientificSection.spectrum => Icons.equalizer,
      ScientificSection.autocorrelation => Icons.waves,
      ScientificSection.pitchHistory => Icons.show_chart,
      ScientificSection.noteStaff => Icons.music_note,
    };
  }

  Widget _buildBody(ThemeData theme, AppLocalizations? l10n) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n?.scientificSectionsDesc ??
              'Enable or reorder panels in Scientific Tuner',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8.0),
        ReorderableListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          itemCount: _sectionOrder.length,
          onReorderItem: (oldIndex, newIndex) {
            setState(() {
              final item = _sectionOrder.removeAt(oldIndex);
              _sectionOrder.insert(newIndex, item);
            });
            widget.onScientificSectionOrderChanged?.call(
              List<ScientificSection>.from(_sectionOrder),
            );
          },
          itemBuilder: (context, index) {
            final section = _sectionOrder[index];
            final enabled = _enabledSections.contains(section);
            return ListTile(
              key: ValueKey('appearance_section_${section.storageKey}'),
              contentPadding: EdgeInsets.zero,
              leading: ReorderableDragStartListener(
                index: index,
                child: const Icon(Icons.drag_handle),
              ),
              title: Row(
                children: [
                  Icon(_sectionIcon(section), size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _sectionLabel(section, l10n),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              trailing: Switch(
                value: enabled,
                onChanged: (v) {
                  setState(() {
                    if (v) {
                      _enabledSections.add(section);
                    } else {
                      _enabledSections.remove(section);
                    }
                  });
                  widget.onScientificSectionEnabledChanged?.call(section, v);
                },
              ),
            );
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final title = l10n?.scientificSections ?? 'Scientific Tuner sections';

    if (widget.asPage) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: _buildBody(theme, l10n),
        ),
      );
    }

    return AlertDialog(
      icon: const Icon(Icons.view_agenda_outlined),
      title: Text(title),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(child: _buildBody(theme, l10n)),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n?.done ?? 'Done'),
        ),
      ],
    );
  }
}

/// Modal dialog (or full-screen page when [asPage] is true) for selecting application language.
class LanguageDialog extends StatelessWidget {
  const LanguageDialog({
    super.key,
    required this.selectedLanguage,
    required this.onSelected,
    this.asPage = false,
  });

  final String? selectedLanguage;
  final ValueChanged<String?> onSelected;
  final bool asPage;

  static const languages = [
    (null, 'System Default'),
    ('cs', 'Čeština (Czech)'),
    ('de', 'Deutsch (German)'),
    ('en', 'English'),
    ('es', 'Español (Spanish)'),
    ('fr', 'Français (French)'),
    ('hu', 'Magyar (Hungarian)'),
    ('it', 'Italiano (Italian)'),
    ('ja', '日本語 (Japanese)'),
    ('nl', 'Nederlands (Dutch)'),
    ('pl', 'Polski (Polish)'),
    ('pt', 'Português (Portuguese)'),
    ('pt-BR', 'Português (Brasil)'),
    ('ro', 'Română (Romanian)'),
    ('ru', 'Русский (Russian)'),
    ('sk', 'Slovenčina (Slovak)'),
    ('sv', 'Svenska (Swedish)'),
    ('tr', 'Türkçe (Turkish)'),
    ('uk', 'Українська (Ukrainian)'),
    ('vi', 'Tiếng Việt (Vietnamese)'),
    ('zh', '简体中文 (Chinese)'),
  ];

  static String labelFor(String? code, AppLocalizations? l10n) {
    if (code == null || code.isEmpty) {
      return l10n?.systemDefault ?? 'System Default';
    }
    for (final entry in languages) {
      if (entry.$1 == code) return entry.$2;
    }
    return code;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final title = l10n?.language ?? 'Language';

    Widget buildList({required bool shrinkWrap}) {
      return ListView.builder(
        shrinkWrap: shrinkWrap,
        itemCount: languages.length,
        itemBuilder: (context, index) {
          final l = languages[index];
          final isSelected = l.$1 == selectedLanguage;
          final label = l.$1 == null ? (l10n?.systemDefault ?? l.$2) : l.$2;

          return ListTile(
            leading: isSelected
                ? Icon(Icons.check_circle, color: theme.colorScheme.primary)
                : const Icon(Icons.radio_button_unchecked),
            title: Text(
              label,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            onTap: () {
              onSelected(l.$1);
              Navigator.of(context).pop();
            },
          );
        },
      );
    }

    if (asPage) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: buildList(shrinkWrap: false),
      );
    }

    return AlertDialog(
      title: Text(title),
      content: SizedBox(
        width: double.maxFinite,
        child: buildList(shrinkWrap: true),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n?.abort ?? 'Cancel'),
        ),
      ],
    );
  }
}

/// Confirmation dialog for resetting all preferences.
class ResetSettingsDialog extends StatelessWidget {
  const ResetSettingsDialog({super.key, required this.onConfirm});

  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(l10n?.resetSettingsConfirmTitle ?? 'Reset All Settings?'),
      content: Text(
        l10n?.resetSettingsConfirmMessage ??
            'This will restore all tuning, DSP, appearance, and audio capture parameters to their default factory values.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n?.abort ?? 'Cancel'),
        ),
        FilledButton(
          onPressed: () {
            Navigator.of(context).pop();
            onConfirm();
          },
          child: Text(l10n?.resetAllSettings ?? 'Reset'),
        ),
      ],
    );
  }
}

/// About Tuner information dialog.
class AboutTunerDialog extends StatelessWidget {
  const AboutTunerDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(l10n?.about ?? 'About Tuner'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n?.highPrecisionAcousticTuner ?? 'High-Precision Acoustic Tuner',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8.0),
          Text(
            l10n?.aboutTunerDesc ??
                'Version 1.0.1\n'
                    'Pure Dart Clean Architecture multi-engine acoustic pitch analyzer.\n\n'
                    'Features 19 historical & modern temperaments, custom Railsback stretch tuning, '
                    'scientific FFT spectrograms, and real-time autocorrelation analysis.',
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n?.dismiss ?? 'Close'),
        ),
      ],
    );
  }
}

/// Modal dialog for selecting musical notation and octave representation.
class NotationDialog extends StatefulWidget {
  const NotationDialog({
    super.key,
    required this.currentNotation,
    required this.currentOctaveNotation,
    required this.onConfirm,
  });

  final String currentNotation;
  final String currentOctaveNotation;
  final void Function(String notation, String octaveNotation) onConfirm;

  @override
  State<NotationDialog> createState() => _NotationDialogState();
}

class _NotationDialogState extends State<NotationDialog> {
  late String _notation;
  late String _octave;

  @override
  void initState() {
    super.initState();
    _notation = widget.currentNotation;
    _octave = widget.currentOctaveNotation;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    const notationOptions = [
      ('Standard (C D E)', 'Regional', 'C-D-E-…-B'),
      ('Solfège', 'Solfège', 'Do-Re-Mi-…-Si'),
      ('International', 'International', 'C-D-E-…-B'),
    ];

    const octaveOptions = [
      ('Scientific', 'Scientific', '… C¹ C² C³ C⁴ …'),
      ('Helmholtz', 'Helmholtz', '… C, C c c\' …'),
      ('Helmholtz Numbered', 'Helmholtz numbered', '… C₁ C c c¹ …'),
    ];

    return AlertDialog(
      title: Text(l10n?.notation ?? 'Notation'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n?.notation ?? 'Notation',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8.0),
            ...notationOptions.map((opt) {
              final isSelected = _notation == opt.$1;
              return ListTile(
                leading: isSelected
                    ? Icon(Icons.check_circle, color: theme.colorScheme.primary)
                    : const Icon(Icons.radio_button_unchecked),
                title: Text(opt.$2),
                subtitle: Text(opt.$3, style: const TextStyle(fontSize: 12)),
                onTap: () => setState(() => _notation = opt.$1),
                contentPadding: EdgeInsets.zero,
              );
            }),
            const Divider(height: 24.0),
            Text(
              l10n?.octaveRepresentation ?? 'Octave representation',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8.0),
            ...octaveOptions.map((opt) {
              final isSelected = _octave == opt.$1;
              return ListTile(
                leading: isSelected
                    ? Icon(Icons.check_circle, color: theme.colorScheme.primary)
                    : const Icon(Icons.radio_button_unchecked),
                title: Text(opt.$2),
                subtitle: Text(opt.$3, style: const TextStyle(fontSize: 12)),
                onTap: () => setState(() => _octave = opt.$1),
                contentPadding: EdgeInsets.zero,
              );
            }),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n?.abort ?? 'Cancel'),
        ),
        FilledButton(
          onPressed: () {
            widget.onConfirm(_notation, _octave);
            Navigator.of(context).pop();
          },
          child: Text(l10n?.done ?? 'Done'),
        ),
      ],
    );
  }
}
