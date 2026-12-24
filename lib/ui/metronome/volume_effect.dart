import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../state/metronome_controller.dart';
import 'effect_card.dart';
import 'metro_dialog.dart';
import 'metro_icon.dart';
import 'metro_slider.dart';

class VolumeCard extends StatelessWidget {
  const VolumeCard({
    super.key,
    required this.controller,
    required this.panel,
    required this.menu,
  });
  final MetronomeController controller;
  final VolumePanel panel;
  final Widget menu;

  Future<void> _edit(BuildContext context) async {
    final l = AppLocalizations.of(context)!;
    var draft = panel.effect.volume;
    final result = await showMetroDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        icon: const MetroIcon('ic_volume_up'),
        title: Text(l.metroVolume),
        content: StatefulBuilder(
          builder: (_, setState) => _VolumeSlider(
            sliderKey: const Key('volume-dialog-slider'),
            value: draft,
            onChanged: (value) => setState(() => draft = value),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l.cancel),
          ),
          TextButton(
            key: const Key('volume-confirm'),
            onPressed: () => Navigator.pop(ctx, draft),
            child: Text(l.confirm),
          ),
        ],
      ),
    );
    if (context.mounted && result != null) {
      controller.editVolume(panel, volume: result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final effect = panel.effect;
    final small = controller.collapsed.contains(panel);
    return EffectCard(
      panel: panel,
      menu: menu,
      icon: 'ic_volume_up',
      title: small
          ? l.metroVolumeAndPercent((100 * effect.volume).round())
          : l.metroVolume,
      enabled: effect.enabled,
      onTap: () => _edit(context),
      onChanged: (enabled) => controller.editVolume(panel, enabled: enabled),
      body: small
          ? null
          : _VolumeSlider(
              sliderKey: Key('${panel.storageKey}-slider'),
              value: effect.volume,
              onChanged: effect.enabled
                  ? (volume) => controller.editVolume(panel, volume: volume)
                  : null,
            ),
    );
  }
}

class _VolumeSlider extends StatelessWidget {
  const _VolumeSlider({
    required this.sliderKey,
    required this.value,
    required this.onChanged,
  });

  final Key sliderKey;
  final double value;
  final ValueChanged<double>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    String percent(double v) => l.metroPercent((100 * v).round());
    final measure = TextPainter(
      text: TextSpan(
        text: percent(1),
        style: DefaultTextStyle.of(context).style,
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.localeOf(context),
    )..layout();
    final width = measure.width.ceilToDouble();
    measure.dispose();
    return Row(
      children: [
        Expanded(
          child: MetroSlider(
            title: l.metroVolume,
            sliderKey: sliderKey,
            value: value,
            format: percent,
            onChanged: onChanged,
          ),
        ),
        const SizedBox(width: 16),
        // Reserve the localized maximum width so the track does not move
        // under the finger when the displayed digit count changes.
        ExcludeSemantics(
          child: SizedBox(
            width: width,
            child: Text(percent(value), maxLines: 1, textAlign: TextAlign.end),
          ),
        ),
      ],
    );
  }
}
