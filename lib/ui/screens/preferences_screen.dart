import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/platform/platform_capabilities.dart';
import '../../data/preferences/app_preferences.dart';
import '../../domain/models/dsp_enums.dart';
import '../../domain/models/note_print_options.dart';
import '../../dsp/pitch/pitch_search_range.dart';
import '../../domain/stretch_tuning/predefined_stretch_tunings.dart';
import '../../domain/stretch_tuning/stretch_tuning.dart';
import '../../domain/temperaments/custom_temperament.dart';
import '../../domain/temperaments/predefined_temperament.dart';
import '../../domain/temperaments/temperament.dart';
import '../../l10n/app_localizations.dart';
import '../../state/metronome_controller.dart';
import '../dialogs/reference_note_dialog.dart';
import '../dialogs/root_note_dialog.dart';
import '../dialogs/temperament_dialog.dart';
import '../metronome/metronome_settings.dart';
import '../preferences/notation_screen.dart';
import '../preferences/preference_dialogs.dart';
import '../preferences/preference_section.dart';
import '../preferences/simple_preference.dart';
import '../preferences/sub_setting_navigation.dart';
import '../preferences/slider_preference.dart';
import '../preferences/switch_preference.dart';
import 'about_screen.dart';
import 'stretch_tuning_overview_screen.dart';

/// Full preferences and settings configuration screen.
///
/// 1:1 parity with Kotlin `de.moekadu.tuner.ui.screens.Preferences`.
class PreferencesScreen extends StatefulWidget {
  const PreferencesScreen({
    super.key,
    required this.preferences,
    this.currentFrequency,
    this.sampleRate = 44100,
    this.detectedFrequencyListenable,
    this.onPreferencesChanged,
    this.customTemperaments = const [],
    this.selectedTemperament,
    this.customStretchTunings = const [],
    this.selectedStretchTuning,
    this.onSelectTemperament,
    this.onAddCustomTemperament,
    this.onUpdateCustomTemperament,
    this.onDeleteCustomTemperament,
    this.onSelectStretchTuning,
    this.onCustomStretchTuningsChanged,
    this.onResetAllSettings,
    this.metronomeController,
  });

  final AppPreferences preferences;
  final double? currentFrequency;
  final int sampleRate;
  final ValueListenable<double?>? detectedFrequencyListenable;
  final VoidCallback? onPreferencesChanged;
  final List<Temperament> customTemperaments;
  final Temperament? selectedTemperament;
  final List<StretchTuning> customStretchTunings;
  final StretchTuning? selectedStretchTuning;
  final ValueChanged<Temperament>? onSelectTemperament;
  final ValueChanged<CustomTemperament>? onAddCustomTemperament;
  final ValueChanged<CustomTemperament>? onUpdateCustomTemperament;
  final ValueChanged<Temperament>? onDeleteCustomTemperament;
  final ValueChanged<StretchTuning>? onSelectStretchTuning;
  final ValueChanged<List<StretchTuning>>? onCustomStretchTuningsChanged;
  final Future<void> Function()? onResetAllSettings;
  final MetronomeController? metronomeController;

  @override
  State<PreferencesScreen> createState() => _PreferencesScreenState();
}

class _PreferencesScreenState extends State<PreferencesScreen> {
  late final AppPreferences _pref;

  @override
  void initState() {
    super.initState();
    _pref = widget.preferences;
    _pref.addListener(_onChanged);
  }

  @override
  void dispose() {
    _pref.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (mounted) {
      setState(() {});
      widget.onPreferencesChanged?.call();
    }
  }

  String _localizedNotationLabel(String raw, AppLocalizations? l10n) {
    switch (NotePrintOptions.parseNotationType(raw)) {
      case NotationType.standard:
        return l10n?.notationStandard ?? 'Standard (Regional)';
      case NotationType.international:
        return l10n?.notationInternational ?? 'International';
      case NotationType.solfege:
        return l10n?.notationSolfege ?? 'Solfège';
      case NotationType.carnatic:
        return l10n?.notationCarnatic ?? 'Carnatic';
      case NotationType.hindustani:
        return l10n?.notationHindustani ?? 'Hindustani';
      case NotationType.byzantine:
        return l10n?.notationByzantine ?? 'Byzantine';
      case NotationType.vietnamese:
        return l10n?.notationVietnamese ?? 'Vietnamese';
    }
  }

  String _localizedOctaveLabel(String raw, AppLocalizations? l10n) {
    switch (NotePrintOptions.parseOctaveNotation(raw)) {
      case OctaveNotation.scientific:
        return l10n?.octaveNotationScientific ?? 'Scientific';
      case OctaveNotation.helmholtz:
        return l10n?.octaveNotationHelmholtz ?? 'Helmholtz';
      case OctaveNotation.helmholtzNumbered:
        return l10n?.octaveNotationHelmholtzNumbered ?? 'Helmholtz numbered';
    }
  }

  String _localizedPitchAlgoLabel(PitchAlgorithm algo, AppLocalizations? l10n) {
    return switch (algo) {
      PitchAlgorithm.mpm => l10n?.pitchAlgoMpm ?? 'MPM (McLeod Pitch Method)',
      PitchAlgorithm.twm => l10n?.pitchAlgoTwm ?? 'TWM (Two-Way Mismatch)',
      PitchAlgorithm.classic =>
        l10n?.pitchAlgoClassic ?? 'Classic (Autocorrelation + Vocoder)',
      PitchAlgorithm.hybridJacobsen =>
        l10n?.pitchAlgoHybrid ?? 'Hybrid Jacobsen (Phase Vocoder + Jacobsen)',
      PitchAlgorithm.pyin =>
        l10n?.pitchAlgoPyin ?? 'pYIN (Probabilistic Continuity Tracking)',
    };
  }

  String _localizedWeightingLabel(
    AcousticWeightingMode mode,
    AppLocalizations? l10n,
  ) {
    return switch (mode) {
      AcousticWeightingMode.none => l10n?.weightingNone ?? 'None (Flat)',
      AcousticWeightingMode.aWeighting =>
        l10n?.acousticWeightingA ?? 'A-Weighting',
      AcousticWeightingMode.cWeighting =>
        l10n?.acousticWeightingC ?? 'C-Weighting',
    };
  }

  String _localizedWindowingLabel(
    WindowingFunction func,
    AppLocalizations? l10n,
  ) {
    return switch (func) {
      WindowingFunction.hanning => l10n?.windowHann ?? 'Hann window',
      WindowingFunction.hamming => l10n?.windowHamming ?? 'Hamming window',
      WindowingFunction.tophat => l10n?.noWindow ?? 'No windowing function',
    };
  }

  void _openSubSetting(
    BuildContext context, {
    required Widget Function(bool asPage) builder,
  }) {
    openSubSetting(context, builder: builder);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final printOptions = NotePrintOptions.fromPreferences(
      _pref,
      languageCode: Localizations.maybeLocaleOf(context)?.languageCode,
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n?.settings ?? 'Settings')),
      body: ListView(
        children: [
          // ==================== BASIC TUNING ====================
          PreferenceSection(title: l10n?.basic ?? 'Basic'),
          SimplePreference(
            title: l10n?.language ?? 'Language',
            subtitle: LanguageDialog.labelFor(_pref.language, l10n),
            icon: Icons.language,
            onTap: () {
              _openSubSetting(
                context,
                builder: (asPage) => LanguageDialog(
                  selectedLanguage: _pref.language,
                  onSelected: (l) => _pref.setLanguage(l),
                  asPage: asPage,
                ),
              );
            },
          ),
          SimplePreference(
            title: l10n?.referenceFrequency ?? 'Reference Pitch',
            subtitle:
                '${printOptions.formatNote(_pref.referenceNote, preferFlat: _pref.preferFlat)} = ${_pref.referenceFrequency.toStringAsFixed(1)} Hz',
            icon: Icons.music_note,
            onTap: () {
              _openSubSetting(
                context,
                builder: (asPage) => ReferenceNoteDialog(
                  initialNote: _pref.referenceNote,
                  initialFrequency: _pref.referenceFrequency,
                  detectedFrequency: widget.currentFrequency,
                  detectedFrequencyListenable:
                      widget.detectedFrequencyListenable,
                  preferFlat: _pref.preferFlat,
                  notePrintOptions: printOptions,
                  temperament:
                      widget.selectedTemperament ??
                      PredefinedTemperaments.findByNameOrCustom(
                        _pref.temperamentName,
                        widget.customTemperaments,
                        rootNote: _pref.rootNote,
                      ),
                  asPage: asPage,
                  onConfirm: (n, f) {
                    _pref.setReferenceNote(n);
                    _pref.setReferenceFrequency(f);
                  },
                ),
              );
            },
          ),
          SimplePreference(
            title: l10n?.temperament ?? 'Temperament',
            subtitle: _pref.temperamentName,
            icon: Icons.tune,
            onTap: () {
              final activeTemp =
                  widget.selectedTemperament ??
                  PredefinedTemperaments.findByNameOrCustom(
                    _pref.temperamentName,
                    widget.customTemperaments,
                    rootNote: _pref.rootNote,
                  );
              _openSubSetting(
                context,
                builder: (asPage) => TemperamentDialog(
                  selectedTemperament: activeTemp,
                  customTemperaments: widget.customTemperaments,
                  rootNote: _pref.rootNote,
                  notePrintOptions: printOptions,
                  preferFlat: _pref.preferFlat,
                  asPage: asPage,
                  onSelectTemperament: (t) {
                    if (widget.onSelectTemperament != null) {
                      widget.onSelectTemperament!(t);
                    } else {
                      _pref.setTemperamentName(t.name);
                    }
                  },
                  onRootNoteChanged: (n) {
                    _pref.setRootNote(n);
                  },
                  onAddCustomTemperament: widget.onAddCustomTemperament,
                  onUpdateCustomTemperament: widget.onUpdateCustomTemperament,
                  onDeleteCustomTemperament: widget.onDeleteCustomTemperament,
                ),
              );
            },
          ),
          SimplePreference(
            title: l10n?.rootNote ?? 'Root Note',
            subtitle: printOptions.formatNote(
              _pref.rootNote,
              withOctave: false,
              preferFlat: _pref.preferFlat,
            ),
            icon: Icons.key,
            onTap: () {
              final activeTemp = PredefinedTemperaments.findByNameOrCustom(
                _pref.temperamentName,
                widget.customTemperaments,
                rootNote: _pref.rootNote,
              );
              _openSubSetting(
                context,
                builder: (asPage) => RootNoteDialog(
                  initialRootNote: _pref.rootNote,
                  temperament: activeTemp,
                  notePrintOptions: printOptions,
                  preferFlat: _pref.preferFlat,
                  asPage: asPage,
                  onDone: (n) => _pref.setRootNote(n),
                ),
              );
            },
          ),
          SliderPreference(
            title: l10n?.toleranceInCents ?? 'In-Tune Tolerance',
            subtitle:
                l10n?.toleranceDesc ??
                'Threshold for green pitch accuracy indicator',
            valueLabel: '±${_pref.toleranceInCents} ¢',
            icon: Icons.adjust,
            value: _pref.toleranceInCents.toDouble(),
            min: 1.0,
            max: 20.0,
            divisions: 19,
            onChanged: (v) => _pref.setToleranceInCents(v.round()),
          ),
          SwitchPreference(
            title: l10n?.preferFlat ?? 'Prefer Flat (♭)',
            subtitle:
                l10n?.preferFlatDesc ??
                'Display accidentals as flat instead of sharp (♯)',
            icon: Icons.music_note_outlined,
            value: _pref.preferFlat,
            onChanged: (v) => _pref.setPreferFlat(v),
          ),
          SimplePreference(
            title: l10n?.notation ?? 'Notation',
            subtitle:
                '${_localizedNotationLabel(_pref.notationType, l10n)}, ${_localizedOctaveLabel(_pref.octaveNotation, l10n)}',
            icon: Icons.queue_music,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (ctx) => NotationScreen(preferences: _pref),
                ),
              );
            },
          ),
          SliderPreference(
            title: l10n?.sensitivity ?? 'Microphone Sensitivity',
            subtitle:
                l10n?.sensitivityDesc ??
                'Input gain threshold for pitch detection',
            valueLabel: '${_pref.sensitivity}%',
            icon: Icons.mic,
            value: _pref.sensitivity.toDouble(),
            min: 0.0,
            max: 100.0,
            divisions: 20,
            onChanged: (v) => _pref.setSensitivity(v.round()),
          ),

          const Divider(),

          // ==================== UI & DISPLAY ====================
          PreferenceSection(title: l10n?.uiSection ?? 'UI & Display'),
          SimplePreference(
            title: l10n?.appearance ?? 'Theme',
            subtitle: _pref.themeMode == ThemeMode.light
                ? (l10n?.lightAppearanceShort ?? 'Light')
                : (_pref.themeMode == ThemeMode.dark
                      ? (l10n?.darkAppearanceShort ?? 'Dark')
                      : (l10n?.systemAppearanceShort ?? 'System Default')),
            icon: Icons.palette_outlined,
            onTap: () {
              _openSubSetting(
                context,
                builder: (asPage) => AppearanceDialog(
                  selectedMode: _pref.themeMode,
                  pureBlack: _pref.pureBlack,
                  useSystemColor: _pref.useSystemColor,
                  asPage: asPage,
                  onSelected: (m) => _pref.setThemeMode(m),
                  onPureBlackChanged: (v) => _pref.setPureBlack(v),
                  onUseSystemColorChanged: (v) => _pref.setUseSystemColor(v),
                ),
              );
            },
          ),
          SimplePreference(
            title: l10n?.scientificSections ?? 'Scientific Tuner sections',
            subtitle:
                l10n?.scientificSectionsDesc ??
                'Enable or reorder panels in Scientific Tuner',
            icon: Icons.view_agenda_outlined,
            onTap: () {
              _openSubSetting(
                context,
                builder: (asPage) => ScientificSectionsDialog(
                  scientificSectionOrder: _pref.scientificSectionOrder,
                  enabledScientificSections: _pref.enabledScientificSections,
                  asPage: asPage,
                  onScientificSectionOrderChanged: (order) =>
                      _pref.setScientificSectionOrder(order),
                  onScientificSectionEnabledChanged: (section, enabled) =>
                      _pref.setScientificSectionEnabled(section, enabled),
                ),
              );
            },
          ),
          SliderPreference(
            title: l10n?.pitchHistoryNoteSpacing ?? 'Pitch graph spacing',
            subtitle:
                l10n?.pitchHistoryNoteSpacingSummary ??
                'Adjust vertical spacing between notes on the pitch graph',
            valueLabel: '${_pref.pitchHistoryNoteSpacing.toStringAsFixed(1)}x',
            icon: Icons.height,
            value: _pref.pitchHistoryNoteSpacing,
            min: 0.3,
            max: 2.0,
            divisions: 17,
            onChanged: (v) => _pref.setPitchHistoryNoteSpacing(
              double.parse(v.toStringAsFixed(1)),
            ),
          ),
          SwitchPreference(
            title:
                l10n?.pitchHistoryExponentialScale ??
                'True pitch scale (exponential)',
            subtitle:
                l10n?.pitchHistoryExponentialScaleSummary ??
                'Use linear frequency axis so note spacing grows exponentially with pitch',
            icon: Icons.trending_up,
            value: _pref.pitchHistoryExponentialScale,
            onChanged: (v) => _pref.setPitchHistoryExponentialScale(v),
          ),
          SwitchPreference(
            title: l10n?.keepScreenOn ?? 'Keep Screen On',
            subtitle:
                l10n?.keepScreenOnDesc ??
                'Prevents display from sleeping while tuning',
            icon: Icons.screen_lock_portrait,
            value: _pref.keepScreenOn,
            onChanged: (v) => _pref.setKeepScreenOn(v),
          ),
          SliderPreference(
            title: l10n?.waveformStrokeWidth ?? 'Waveform Stroke Width',
            subtitle:
                l10n?.waveformStrokeWidthSummary(
                  _pref.waveformStrokeWidth.toStringAsFixed(1),
                ) ??
                'Line thickness for waveform and analysis curves',
            valueLabel: '${_pref.waveformStrokeWidth.toStringAsFixed(1)} px',
            icon: Icons.line_weight,
            value: _pref.waveformStrokeWidth,
            min: 1.0,
            max: 5.0,
            divisions: 8,
            onChanged: (v) => _pref.setWaveformStrokeWidth(
              double.parse(v.toStringAsFixed(1)),
            ),
          ),
          SwitchPreference(
            title: l10n?.showStaffTargetNote ?? 'Show target note on staff',
            subtitle:
                l10n?.showStaffTargetNoteSummary ??
                'Display reference pitch note head on the classical staff (left)',
            icon: Icons.flag_outlined,
            value: _pref.showStaffTargetNote,
            onChanged: (v) => _pref.setShowStaffTargetNote(v),
          ),
          SwitchPreference(
            title: l10n?.showStaffCurrentNote ?? 'Show current pitch on staff',
            subtitle:
                l10n?.showStaffCurrentNoteSummary ??
                'Display real-time measured singing/playing pitch on staff (right)',
            icon: Icons.graphic_eq,
            value: _pref.showStaffCurrentNote,
            onChanged: (v) => _pref.setShowStaffCurrentNote(v),
          ),
          SwitchPreference(
            title: l10n?.chromaticAsStaff ?? 'Chromatic as Staff',
            subtitle:
                l10n?.chromaticAsStaffDesc ??
                l10n?.chromaticAsStaffSummary ??
                'Display musical stave in chromatic instrument mode',
            icon: Icons.piano,
            value: _pref.chromaticAsStaff,
            onChanged: (v) => _pref.setChromaticAsStaff(v),
          ),

          const Divider(),

          // ==================== ADVANCED ACOUSTIC DSP ====================
          PreferenceSection(
            title: l10n?.advancedAcousticDsp ?? 'Advanced Acoustic DSP',
          ),
          SimplePreference(
            title: l10n?.pitchAlgorithm ?? 'Pitch Algorithm',
            subtitle: _localizedPitchAlgoLabel(_pref.pitchAlgorithm, l10n),
            icon: Icons.auto_graph,
            onTap: () {
              _openSubSetting(
                context,
                builder: (asPage) => PitchAlgorithmDialog(
                  selectedAlgorithm: _pref.pitchAlgorithm,
                  onSelected: (a) => _pref.setPitchAlgorithm(a),
                  asPage: asPage,
                ),
              );
            },
          ),
          SimplePreference(
            title: l10n?.acousticWeighting ?? 'Acoustic Weighting',
            subtitle: _localizedWeightingLabel(_pref.acousticWeighting, l10n),
            icon: Icons.graphic_eq,
            onTap: () {
              _openSubSetting(
                context,
                builder: (asPage) => AcousticWeightingDialog(
                  selectedMode: _pref.acousticWeighting,
                  onSelected: (w) => _pref.setAcousticWeighting(w),
                  asPage: asPage,
                ),
              );
            },
          ),
          SwitchPreference(
            title: l10n?.octaveJumpGate ?? 'Octave Jump Gate',
            subtitle:
                l10n?.octaveJumpGateDesc ??
                'Eliminates transient harmonic doubling attacks',
            icon: Icons.electric_bolt,
            value: _pref.octaveJumpGate,
            onChanged: (v) => _pref.setOctaveJumpGate(v),
          ),
          SwitchPreference(
            title: l10n?.medianFilter ?? '3-Tap Median Filter',
            subtitle:
                l10n?.medianFilterDesc ??
                'Filters anomalous single-frame pitch spikes',
            icon: Icons.filter_alt,
            value: _pref.medianFilter,
            onChanged: (v) => _pref.setMedianFilter(v),
          ),

          // Conditional MPM Settings
          if (_pref.pitchAlgorithm == PitchAlgorithm.mpm) ...[
            SliderPreference(
              title: l10n?.mpmCutoffClarity ?? 'MPM Cutoff Clarity',
              subtitle:
                  l10n?.mpmCutoffClaritySummary ??
                  'Minimum NSDF periodicity clarity required for voiced tone',
              valueLabel: _pref.mpmCutoffClarity.toStringAsFixed(2),
              icon: Icons.tune,
              value: _pref.mpmCutoffClarity,
              min: 0.10,
              max: 0.95,
              divisions: 17,
              onChanged: (v) =>
                  _pref.setMpmCutoffClarity(double.parse(v.toStringAsFixed(2))),
            ),
            SliderPreference(
              title: l10n?.mpmPeakThresholdRatio ?? 'MPM Peak Threshold Ratio',
              subtitle:
                  l10n?.mpmPeakThresholdRatioSummary ??
                  'Sub-harmonic peak ratio applied to global maximum',
              valueLabel: _pref.mpmPeakThresholdRatio.toStringAsFixed(2),
              icon: Icons.compress,
              value: _pref.mpmPeakThresholdRatio,
              min: 0.50,
              max: 0.99,
              divisions: 49,
              onChanged: (v) => _pref.setMpmPeakThresholdRatio(
                double.parse(v.toStringAsFixed(2)),
              ),
            ),
          ],

          // Conditional TWM Settings
          if (_pref.pitchAlgorithm == PitchAlgorithm.twm) ...[
            SliderPreference(
              title: l10n?.twmMaxHarmonics ?? 'TWM Max Harmonics',
              subtitle:
                  l10n?.twmMaxHarmonicsSummary ??
                  'Maximum predicted harmonics evaluated in Two-Way Mismatch',
              valueLabel: '${_pref.twmMaxHarmonics}',
              icon: Icons.format_list_numbered,
              value: _pref.twmMaxHarmonics.toDouble(),
              min: 3.0,
              max: 25.0,
              divisions: 22,
              onChanged: (v) => _pref.setTwmMaxHarmonics(v.round()),
            ),
            SliderPreference(
              title: l10n?.twmMaxMismatchError ?? 'TWM Max Mismatch Error',
              subtitle:
                  l10n?.twmMaxMismatchErrorSummary ??
                  'Maximum acceptable harmonic mismatch error threshold',
              valueLabel: _pref.twmMaxMismatchError.toStringAsFixed(2),
              icon: Icons.error_outline,
              value: _pref.twmMaxMismatchError,
              min: 0.10,
              max: 1.00,
              divisions: 18,
              onChanged: (v) => _pref.setTwmMaxMismatchError(
                double.parse(v.toStringAsFixed(2)),
              ),
            ),
            SliderPreference(
              title: l10n?.twmInharmonicity ?? 'String Inharmonicity (B)',
              subtitle:
                  l10n?.twmInharmonicitySummary ??
                  'Stiff string dispersion coefficient for acoustic pianos and harpsichords',
              valueLabel: _pref.twmInharmonicity.toStringAsFixed(4),
              icon: Icons.piano,
              value: _pref.twmInharmonicity.clamp(0.0, 0.005),
              min: 0.0,
              max: 0.005,
              divisions: 50,
              onChanged: (v) =>
                  _pref.setTwmInharmonicity(double.parse(v.toStringAsFixed(4))),
            ),
          ],

          const Divider(),

          // ==================== EXPERT / SCIENTIFIC ====================
          PreferenceSection(title: l10n?.expert ?? 'Expert / Scientific Mode'),
          SwitchPreference(
            title: l10n?.scientificMode ?? 'Scientific Mode',
            subtitle:
                l10n?.scientificModeDesc ??
                'Enable FFT spectrum and correlation analysis views',
            icon: Icons.science,
            value: _pref.scientificMode,
            onChanged: (v) => _pref.setScientificMode(v),
          ),
          SliderPreference(
            title: l10n?.numMovingAverage ?? 'Moving Average Smoothing',
            subtitle:
                l10n?.numMovingAverageDesc ??
                'Taps for outlier-removing smoothing buffer',
            valueLabel:
                l10n?.framesCount(_pref.numMovingAverage) ??
                '${_pref.numMovingAverage} frames',
            icon: Icons.timeline,
            value: _pref.numMovingAverage.toDouble(),
            min: 1.0,
            max: 15.0,
            divisions: 14,
            onChanged: (v) => _pref.setNumMovingAverage(v.round()),
          ),
          SimplePreference(
            title: l10n?.stretchTuning ?? 'Stretch Tuning',
            subtitle: _pref.stretchTuningName,
            icon: Icons.stacked_line_chart,
            onTap: () {
              final activeStretch =
                  widget.selectedStretchTuning ??
                  PredefinedStretchTunings.findByName(
                    _pref.stretchTuningName,
                    customStretchTunings: widget.customStretchTunings,
                  );
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => StretchTuningOverviewScreen(
                    selectedStretchTuningId: activeStretch.stableId,
                    customStretchTunings: widget.customStretchTunings,
                    onSelectStretchTuning: (st) {
                      if (widget.onSelectStretchTuning != null) {
                        widget.onSelectStretchTuning!(st);
                      } else {
                        _pref.setStretchTuningName(st.name);
                      }
                    },
                    onCustomStretchTuningsChanged:
                        widget.onCustomStretchTuningsChanged,
                  ),
                ),
              );
            },
          ),
          SliderPreference(
            title: l10n?.windowSize ?? 'FFT Window Size',
            subtitle:
                '${l10n?.windowSizeDesc ?? 'Analysis buffer sample length'} · '
                '${l10n?.pitchSearchFloor ?? 'Search floor'} '
                '${PitchSearchRange.minimumFrequency(sampleRate: widget.sampleRate, windowSize: _pref.windowSize, algorithm: _pref.pitchAlgorithm, weighting: _pref.acousticWeighting).toStringAsFixed(1)} Hz '
                '@ ${widget.sampleRate} Hz',
            valueLabel:
                l10n?.samplesCount(_pref.windowSize) ??
                '${_pref.windowSize} samples',
            icon: Icons.view_column,
            value: _pref.windowSizeExponent.toDouble(),
            min: 7.0,
            max: 15.0,
            divisions: 8,
            onChanged: (v) => _pref.setWindowSizeExponent(v.round()),
          ),
          SimplePreference(
            title: l10n?.windowingFunction ?? 'Windowing Function',
            subtitle: _localizedWindowingLabel(_pref.windowingFunction, l10n),
            icon: Icons.waves,
            onTap: () {
              _openSubSetting(
                context,
                builder: (asPage) => WindowingFunctionDialog(
                  selectedWindowing: _pref.windowingFunction,
                  onSelected: (wf) => _pref.setWindowingFunction(wf),
                  asPage: asPage,
                ),
              );
            },
          ),
          SliderPreference(
            title: l10n?.overlap ?? 'Buffer Overlap',
            subtitle: l10n?.overlapDesc ?? 'Consecutive analysis frame overlap',
            valueLabel: '${_pref.overlapPercent}%',
            icon: Icons.layers,
            value: _pref.overlapPercent.toDouble(),
            min: 0.0,
            max: 80.0,
            divisions: 16,
            onChanged: (v) => _pref.setOverlapPercent(v.round()),
          ),
          SliderPreference(
            title: l10n?.pitchHistoryDuration ?? 'Pitch History Duration',
            subtitle:
                l10n?.pitchHistoryDurationDesc ??
                'Time window shown on pitch history plot',
            valueLabel: '${_pref.pitchHistoryDuration.toStringAsFixed(1)} s',
            icon: Icons.history,
            value: _pref.pitchHistoryDuration,
            min: 0.5,
            max: 10.0,
            divisions: 19,
            onChanged: (v) => _pref.setPitchHistoryDuration(v),
          ),
          SliderPreference(
            title: l10n?.pitchHistoryNumFaultyValues ?? 'Jump to New Pitch',
            subtitle: _pref.pitchHistoryNumFaultyValues == 1
                ? (l10n?.jumpToNewPitchDirect ??
                      'Directly jump to new pitch result')
                : (l10n?.jumpToNewPitchMultiple(
                        _pref.pitchHistoryNumFaultyValues,
                      ) ??
                      'After ${_pref.pitchHistoryNumFaultyValues} similar pitch results'),
            valueLabel: '${_pref.pitchHistoryNumFaultyValues}',
            icon: Icons.alt_route,
            value: _pref.pitchHistoryNumFaultyValues.toDouble(),
            min: 1.0,
            max: 12.0,
            divisions: 11,
            onChanged: (v) => _pref.setPitchHistoryNumFaultyValues(v.round()),
          ),
          SliderPreference(
            title: l10n?.capture ?? 'Audio Capture Duration',
            subtitle:
                l10n?.audioCaptureDesc ??
                'WAV export buffer capacity (0s disables export button)',
            valueLabel: _pref.waveWriterDuration == 0
                ? (l10n?.audioCaptureDisabled ?? 'Disabled')
                : '${_pref.waveWriterDuration} s',
            icon: Icons.audio_file,
            value: _pref.waveWriterDuration.toDouble(),
            min: 0.0,
            max: 5.0,
            divisions: 5,
            onChanged: (v) => _pref.setWaveWriterDuration(v.round()),
          ),

          const Divider(),

          // ==================== METRONOME ====================
          if (widget.metronomeController != null) ...[
            MetronomeSettingsSection(
              controller: widget.metronomeController!,
              includeShared: false,
              includeResetAndAbout: false,
            ),
            const Divider(),
          ],

          // ==================== OTHERS ====================
          PreferenceSection(title: l10n?.others ?? 'Others'),
          if (PlatformCapabilities.supportsDisplayOnLockScreen)
            SwitchPreference(
              title: l10n?.displayOnLockScreen ?? 'Display on Lock Screen',
              subtitle:
                  l10n?.displayOnLockScreenDesc ??
                  'Allows tuner to be active over device lock screen',
              icon: Icons.lock_outline,
              value: _pref.displayOnLockScreen,
              onChanged: (v) => _pref.setDisplayOnLockScreen(v),
            ),
          SimplePreference(
            title: l10n?.resetAllSettings ?? 'Reset All Settings',
            subtitle:
                l10n?.resetAllSettingsDesc ??
                'Restore factory default parameters',
            icon: Icons.restore,
            onTap: () {
              showDialog<void>(
                context: context,
                builder: (ctx) => ResetSettingsDialog(
                  onConfirm: () async {
                    if (widget.onResetAllSettings != null) {
                      await widget.onResetAllSettings!();
                    } else {
                      await _pref.resetToDefaults();
                    }
                    widget.metronomeController?.resetPracticeSettings();
                    if (mounted) {
                      setState(() {});
                    }
                  },
                ),
              );
            },
          ),
          SimplePreference(
            title: l10n?.about ?? 'About',
            subtitle:
                l10n?.aboutAppSummary ??
                'Version, repository, license, and third-party notices',
            icon: Icons.info_outline,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
              );
            },
          ),
          const SizedBox(height: 24.0),
        ],
      ),
    );
  }
}
