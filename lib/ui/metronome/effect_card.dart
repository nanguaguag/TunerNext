import 'package:flutter/material.dart';

import '../../audio/metronome_mixer.dart';
import '../../state/metronome_controller.dart';
import 'metro_icon.dart';

/// A ten-digit countdown can wrap below the title without covering the menu.
class CycleCountdown extends StatelessWidget {
  const CycleCountdown({
    super.key,
    required this.label,
    required this.panel,
    required this.position,
    required this.remaining,
    this.dotAtZero = false,
  });

  final Widget label;
  final EffectPanel panel;
  final ValueNotifier<Playhead?> position;
  final int? Function(Playhead) remaining;
  final bool dotAtZero;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: position,
    child: label,
    builder: (_, head, child) {
      final left = head == null ? null : remaining(head);
      if (left == null) return child!;
      return Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Wrap(
          spacing: 4,
          children: [
            Padding(padding: const EdgeInsets.only(top: 4), child: child),
            Badge(
              key: Key('${panel.storageKey}-countdown'),
              smallSize: 5,
              label: dotAtZero && left == 0 ? null : Text('$left'),
            ),
          ],
        ),
      );
    },
  );
}

/// Common controls and spacing from the original WidgetContainer.
class EffectCard extends StatelessWidget {
  const EffectCard({
    super.key,
    required this.panel,
    required this.menu,
    required this.icon,
    required this.title,
    required this.enabled,
    required this.onChanged,
    required this.onTap,
    this.body,
    this.decorateTitle,
  });

  final EffectPanel panel;
  final Widget menu;
  final String icon;
  final String title;
  final bool enabled;
  final ValueChanged<bool> onChanged;
  final VoidCallback onTap;
  final Widget? body;
  final Widget Function(Widget)? decorateTitle;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final alpha = enabled ? 1.0 : .38;
    final foreground = colors.onSurface.withValues(alpha: alpha);
    final theme = Theme.of(context).textTheme;
    final label = Text(
      title,
      style: theme.bodyLarge?.copyWith(color: foreground),
    );
    return Material(
      color: colors.surfaceContainer.withValues(alpha: alpha),
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key(panel.storageKey),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 16),
              child: Row(
                children: [
                  Semantics(
                    label: title,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Switch(
                          key: Key('${panel.storageKey}-switch'),
                          value: enabled,
                          // Reserve the larger M3 thumb for the original SVG.
                          thumbIcon: const WidgetStatePropertyAll(Icon(null)),
                          onChanged: onChanged,
                        ),
                        IgnorePointer(
                          child: AnimatedSlide(
                            duration: const Duration(milliseconds: 150),
                            offset: Offset((enabled ? 10 : -10) / 16, 0),
                            child: MetroIcon(
                              icon,
                              size: 16,
                              color: enabled ? colors.primary : colors.surface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: decorateTitle?.call(label) ?? label,
                    ),
                  ),
                  menu,
                ],
              ),
            ),
            if (body != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: DefaultTextStyle.merge(
                  style: theme.bodyMedium?.copyWith(color: foreground),
                  child: body!,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
