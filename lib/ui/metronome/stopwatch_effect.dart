// Adapted from Metronome WidgetStopwatch and StopwatchEffectDialog (GPL-3.0).
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';
import '../../state/metronome_controller.dart';
import 'effect_card.dart';
import 'metro_dialog.dart';
import 'metro_icon.dart';
import 'metro_slider.dart';

Future<void> editStopwatchDialog(
  BuildContext context,
  MetronomeController controller, [
  StopwatchPanel? panel,
]) async {
  final l = AppLocalizations.of(context)!;
  final format = NumberFormat('0.0', l.localeName);
  final initial = panel?.effect;
  var countTime = initial?.countTime ?? true;
  var periodMillis = initial?.periodMillis ?? 1000;
  var countBars = initial?.countBars ?? false;
  var countBeats = initial?.countBeats ?? false;
  final confirmed = await showMetroDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      scrollable: true,
      icon: const MetroIcon('timer_24px'),
      title: Text(l.metroStopwatch),
      content: StatefulBuilder(
        builder: (context, setState) {
          Widget choice(
            String key,
            String title,
            bool value,
            ValueChanged<bool> onChanged,
          ) => CheckboxListTile(
            key: Key('stopwatch-$key'),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            horizontalTitleGap: 0,
            minTileHeight: 40,
            value: value,
            onChanged: (v) => setState(() => onChanged(v!)),
            title: Text(title, style: Theme.of(context).textTheme.bodyMedium),
          );
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              choice('time', l.metroTakeTime, countTime, (v) => countTime = v),
              AnimatedSize(
                duration: const Duration(milliseconds: 180),
                alignment: Alignment.topCenter,
                child: countTime
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                            child: MetroSlider(
                              title: l.metroTakeTime,
                              sliderKey: const Key('stopwatch-period'),
                              min: 1,
                              max: 10,
                              divisions: 9,
                              value: periodMillis / 100,
                              format: (v) =>
                                  l.metroSeconds(format.format(v / 10)),
                              onChanged: (v) => setState(
                                () => periodMillis = v.round() * 100,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
                            child: Text(
                              l.metroTimeInterval(
                                format.format(periodMillis / 1000),
                              ),
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                          ),
                        ],
                      )
                    : const SizedBox.shrink(),
              ),
              choice('bars', l.metroCountBars, countBars, (v) => countBars = v),
              choice(
                'beats',
                l.metroCountBeats,
                countBeats,
                (v) => countBeats = v,
              ),
            ],
          );
        },
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
        TextButton(
          key: const Key('stopwatch-confirm'),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l.confirm),
        ),
      ],
    ),
  );
  if (!context.mounted || confirmed != true) return;
  if (panel == null) {
    controller.addStopwatch(
      countTime: countTime,
      periodMillis: periodMillis,
      countBars: countBars,
      countBeats: countBeats,
    );
  } else {
    controller.editStopwatch(
      panel,
      countTime: countTime,
      periodMillis: periodMillis,
      countBars: countBars,
      countBeats: countBeats,
    );
  }
}

class StopwatchCard extends StatelessWidget {
  const StopwatchCard({
    super.key,
    required this.controller,
    required this.panel,
    required this.menu,
  });

  final MetronomeController controller;
  final StopwatchPanel panel;
  final Widget menu;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final effect = panel.effect;
    final small = controller.collapsed.contains(panel);
    final format = NumberFormat(
      effect.periodMillis == 1000 ? '0' : '0.0',
      l.localeName,
    );
    final style = Theme.of(context).textTheme;
    Widget counter(String key, String value, String label) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            key: Key('${panel.storageKey}-$key'),
            style: style.headlineSmall,
          ),
        ),
        Text(label, style: style.labelSmall, textAlign: TextAlign.center),
      ],
    );

    Widget display([Widget? title]) => ValueListenableBuilder(
      valueListenable: controller.reading,
      child: title,
      builder: (context, reading, child) {
        final seconds = format.format(effect.seconds(reading));
        if (child != null) {
          return Wrap(
            spacing: 8,
            children: [
              child,
              if (effect.countTime)
                Text(l.metroSeconds(seconds))
              else if (effect.countBeats)
                Text('${reading.beats}'),
            ],
          );
        }
        return SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceAround,
            spacing: 8,
            runSpacing: 8,
            children: [
              if (effect.countTime)
                counter('seconds', seconds, l.metroSecondsWord),
              if (effect.countBars)
                counter('bars', '${reading.bars}', l.metroBars),
              if (effect.countBeats)
                counter('beats', '${reading.beats}', l.metroBeats),
            ],
          ),
        );
      },
    );

    return EffectCard(
      panel: panel,
      menu: menu,
      icon: 'timer_24px',
      title: l.metroStopwatch,
      enabled: effect.enabled,
      onChanged: (enabled) => controller.editStopwatch(panel, enabled: enabled),
      onTap: () => editStopwatchDialog(context, controller, panel),
      decorateTitle: small && effect.enabled ? display : null,
      body: !small && effect.enabled ? display() : null,
    );
  }
}
