import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/platform/platform_capabilities.dart';
import '../../data/preferences/app_preferences.dart';
import '../../domain/metronome/rhythm.dart';
import '../../l10n/app_localizations.dart';
import '../../state/metronome_controller.dart';
import '../preferences/preference_dialogs.dart';
import 'metro_dialog.dart';
import 'metro_icon.dart';
import 'metro_slider.dart';
import 'sound_banks_screen.dart';
import 'tempo_dialogs.dart';

class MetronomeSettingsSection extends StatefulWidget {
  const MetronomeSettingsSection({
    super.key,
    required this.controller,
    this.includeShared = false,
    this.includeResetAndAbout = true,
  });
  final MetronomeController controller;
  final bool includeShared;
  final bool includeResetAndAbout;

  @override
  State<MetronomeSettingsSection> createState() =>
      _MetronomeSettingsSectionState();
}

class _MetronomeSettingsSectionState extends State<MetronomeSettingsSection> {
  static const _audio = MethodChannel('de.moekadu.tuner/metronome');
  bool _hasVibrator = false;

  @override
  void initState() {
    super.initState();
    _info().then((info) {
      if (mounted && info['vibrator'] == true) {
        setState(() => _hasVibrator = true);
      }
    });
  }

  Future<Map<String, dynamic>> _info() async {
    try {
      return await _audio.invokeMapMethod<String, dynamic>('info') ?? {};
    } on MissingPluginException {
      return {};
    } on PlatformException {
      return {};
    }
  }

  Widget section(String title) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(56, 16, 16, 8),
    child: Text(
      title,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        color: Theme.of(context).colorScheme.primary,
      ),
    ),
  );

  Widget adjustment(
    String key,
    String icon,
    String title,
    String Function(int) format,
    int value,
    ValueChanged<int>? change, {
    int min = -200,
    int max = 200,
  }) => Column(
    children: [
      // The slider itself exposes the title, value and enabled state.
      ExcludeSemantics(
        child: ListTile(
          enabled: change != null,
          leading: MetroIcon(icon),
          title: Text(title),
          subtitle: Text(format(value)),
        ),
      ),
      Padding(
        padding: const EdgeInsetsDirectional.only(start: 48, end: 12),
        child: MetroSlider(
          sliderKey: Key(key),
          title: title,
          format: (v) => format(v.round()),
          min: min.toDouble(),
          max: max.toDouble(),
          divisions: max - min,
          value: value.toDouble(),
          label: format(value),
          onChanged: change == null ? null : (v) => change(v.round()),
        ),
      ),
    ],
  );

  // Keep LanguageSelections in the same order as the Android dialog, then
  // append the other tuner locales without changing the tuner's own menu.
  static const _referenceLanguages = {
    'en': 'English',
    'fr': 'Français',
    'de': 'Deutsch',
    'nl': 'Nederlands',
    'pt-BR': 'Português Brasileiro',
    'ro': 'Română',
    'ru': 'Русский',
    'sk': 'Slovenčina',
    'es': 'Español',
    'tr': 'Türkçe',
    'uk': 'Українська',
    'zh': '简体中文',
  };

  Future<void> _language(AppPreferences prefs) => showMetroDialog<void>(
    context: context,
    builder: (ctx) {
      final l = AppLocalizations.of(ctx)!;
      final choices = {
        '': l.systemDefault,
        ..._referenceLanguages,
        for (final (tag, name) in LanguageDialog.languages)
          if (tag != null && !_referenceLanguages.containsKey(tag)) tag: name,
      };
      return AlertDialog(
        icon: const MetroIcon('language_24px'),
        title: Text(l.language),
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        scrollable: true,
        content: RadioGroup<String>(
          groupValue: prefs.language ?? '',
          onChanged: (value) {
            prefs.setLanguage(value == '' ? null : value);
            Navigator.pop(ctx);
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final entry in choices.entries)
                RadioListTile<String>(
                  value: entry.key,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                  title: Text(entry.value),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.abort)),
        ],
      );
    },
  );

  Future<void> _appearance(AppPreferences prefs) => showMetroDialog<void>(
    context: context,
    builder: (ctx) {
      final l = AppLocalizations.of(ctx)!;
      return AlertDialog(
        icon: const MetroIcon('ic_appearance'),
        title: Text(l.appearance),
        scrollable: true,
        content: ListenableBuilder(
          listenable: prefs,
          builder: (_, _) => RadioGroup<ThemeMode>(
            groupValue: prefs.themeMode,
            onChanged: (mode) {
              if (mode != null) prefs.setThemeMode(mode);
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (mode, label) in [
                  (ThemeMode.system, l.systemAppearanceShort),
                  (ThemeMode.light, l.lightAppearanceShort),
                  (ThemeMode.dark, l.darkAppearanceShort),
                ])
                  RadioListTile<ThemeMode>(
                    value: mode,
                    title: Text(label),
                    contentPadding: EdgeInsets.zero,
                  ),
                const Divider(),
                CheckboxListTile(
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  title: Text(l.blackNightMode),
                  value: prefs.pureBlack,
                  onChanged: (v) => prefs.setPureBlack(v!),
                ),
                if (PlatformCapabilities.supportsSystemAccentColor)
                  CheckboxListTile(
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                    title: Text(l.systemColorAccents),
                    value: prefs.useSystemColor,
                    onChanged: (v) => prefs.setUseSystemColor(v!),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.done)),
        ],
      );
    },
  );

  Future<void> _reset() async {
    final l = AppLocalizations.of(context)!;
    final confirm = await showMetroDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const MetroIcon('ic_reset'),
        title: Text(l.resetAllSettings),
        scrollable: true,
        content: Text(l.resetSettingsPrompt),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.no),
          ),
          TextButton(
            key: const Key('confirm-metro-reset'),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.yes),
          ),
        ],
      ),
    );
    if (mounted && confirm == true) widget.controller.resetPracticeSettings();
  }

  Future<void> _link(String method, String url) async {
    const channel = MethodChannel('de.moekadu.tuner/transport');
    try {
      if (await channel.invokeMethod<bool>(method) == true) return;
    } on MissingPluginException {
      // The selectable address also works on hosts without a browser.
    }
    if (!mounted) return;
    await showMetroDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: SelectableText(url),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppLocalizations.of(ctx)!.ok),
          ),
        ],
      ),
    );
  }

  Future<void> _about() async {
    final info = await _info();
    if (!mounted) return;
    final l = AppLocalizations.of(context)!;
    final queued = info['queuedMs'] as int? ?? 0;
    final audioApi =
        info['audioApi'] as String? ??
        PlatformCapabilities.defaultMetronomeAudioApi;
    await showMetroDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        icon: const MetroIcon('info_24px'),
        title: Text(l.about),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.metroAppName),
            const Divider(),
            if (info['version'] != null)
              Text('${l.version}  ${info['version']}'),
            Text(l.licenseGplShort),
            const Divider(),
            Text('${l.metroSampleRate}  ${l.hertz(Tempo.sampleRate)}'),
            Text('${l.metroAudioApi}  $audioApi'),
            if (queued > 0)
              Text('${l.metroQueue}  ${l.metroMilliseconds(queued)}'),
            const Divider(),
            Text(l.sourceCode),
            TextButton(
              onPressed: () =>
                  _link('source', 'https://codeberg.org/thetwom/metronome'),
              child: const Text('codeberg.org'),
            ),
            Text(l.metroTranslations),
            TextButton(
              onPressed: () => _link(
                'translations',
                'https://translate.codeberg.org/projects/metronome',
              ),
              child: const Text('translate.codeberg.org'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l.acknowledged),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final controller = widget.controller;
    final prefs = controller.preferences;
    return ListenableBuilder(
      listenable: prefs == null
          ? controller
          : Listenable.merge([controller, prefs]),
      builder: (context, _) {
        final t = controller.tempo;
        final f = controller.feedback;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.includeShared) ...[
              section(l.basic),
              if (prefs != null) ...[
                ListTile(
                  key: const Key('metro-language'),
                  leading: const MetroIcon('language_24px'),
                  title: Text(l.language),
                  subtitle: Text(
                    _referenceLanguages[prefs.language] ??
                        LanguageDialog.labelFor(prefs.language, l),
                  ),
                  onTap: () => _language(prefs),
                ),
                ListTile(
                  key: const Key('metro-appearance'),
                  leading: const MetroIcon('ic_appearance'),
                  title: Text(l.appearance),
                  subtitle: Text(switch (prefs.themeMode) {
                    ThemeMode.light => l.lightAppearanceShort,
                    ThemeMode.dark => l.darkAppearanceShort,
                    ThemeMode.system => l.systemAppearanceShort,
                  }),
                  onTap: () => _appearance(prefs),
                ),
                SwitchListTile(
                  key: const Key('metro-awake'),
                  secondary: const MetroIcon('ic_screen_on'),
                  title: Text(l.keepScreenOn),
                  value: prefs.keepScreenOn,
                  onChanged: prefs.setKeepScreenOn,
                ),
                if (PlatformCapabilities.supportsDisplayOnLockScreen)
                  SwitchListTile(
                    key: const Key('metro-lock'),
                    secondary: const Icon(Icons.lock_outline),
                    title: Text(l.displayOnLockScreen),
                    value: prefs.displayOnLockScreen,
                    onChanged: prefs.setDisplayOnLockScreen,
                  ),
              ],
            ] else
              section(l.metroAppName),
            SoundBankPreference(controller),
            const Divider(),
            section(l.metroVisualization),
            adjustment(
              'visual-delay',
              'ic_flash_delay',
              l.metroDelayVisualEffects,
              l.metroMilliseconds,
              f.visualMs,
              (v) => controller.setFeedback(f.change(visualMs: v)),
            ),
            ListTile(
              leading: const MetroIcon('ic_flash'),
              title: Text(l.metroTickVisualization),
              onTap: () => showTickStyle(context, controller),
            ),
            const Divider(),
            section(l.metroSpeedSelection),
            adjustment(
              'tempo-step',
              'ic_step',
              l.metroSpeedIncrement,
              (i) => '${tempoText(context, Tempo.steps[i])} bpm',
              Tempo.steps.indexOf(t.step),
              (v) => controller.setTempo(t.change(step: Tempo.steps[v])),
              min: 0,
              max: Tempo.steps.length - 1,
            ),
            ListTile(
              leading: const MetroIcon('ic_minmax'),
              title: Text(l.metroSpeedLimits),
              subtitle: Text(
                '${tempoText(context, t.min)} – ${tempoText(context, t.max)} bpm',
              ),
              onTap: () => showBpmDialog(context, controller, limits: true),
            ),
            ListTile(
              leading: const MetroIcon('ic_sensitivity'),
              title: Text(l.metroSpeedChangingSensitivity),
              subtitle: Text(l.metroStepsPerCm(controller.sensitivity)),
              onTap: () => showSensitivity(context, controller),
            ),
            if (_hasVibrator) ...[
              const Divider(),
              section(l.metroVibration),
              SwitchListTile(
                key: const Key('vibrating-notes'),
                secondary: const MetroIcon('ic_vibrating_note'),
                title: Text(l.metroVibratingNotes),
                value: f.vibrate,
                onChanged: (v) => controller.setFeedback(f.change(vibrate: v)),
              ),
              adjustment(
                'vibration-strength',
                'ic_vibrating_note_strength',
                l.metroVibrationStrength,
                l.percent,
                f.strength,
                f.vibrate
                    ? (v) => controller.setFeedback(f.change(strength: v))
                    : null,
                min: 0,
                max: 100,
              ),
              adjustment(
                'vibration-delay',
                'ic_vibrating_note_delay',
                l.metroVibrationDelay,
                l.metroMilliseconds,
                f.vibrationMs,
                f.vibrate
                    ? (v) => controller.setFeedback(f.change(vibrationMs: v))
                    : null,
              ),
            ],
            if (widget.includeResetAndAbout) ...[
              const Divider(),
              section(l.others),
              ListTile(
                key: const Key('metro-reset'),
                leading: const MetroIcon('ic_reset'),
                title: Text(l.resetAllSettings),
                onTap: _reset,
              ),
              ListTile(
                key: const Key('metro-about'),
                leading: const MetroIcon('info_24px'),
                title: Text(l.about),
                onTap: _about,
              ),
            ],
          ],
        );
      },
    );
  }
}

class TempoSettings extends StatelessWidget {
  const TempoSettings({super.key, required this.controller});
  final MetronomeController controller;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        titleSpacing: 0,
        leading: IconButton(
          icon: const MetroIcon('arrow_back_24px'),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(l.settings),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: MetronomeSettingsSection(
            controller: controller,
            includeShared: true,
          ),
        ),
      ),
    );
  }
}
