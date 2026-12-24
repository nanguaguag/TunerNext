// Adapted from Metronome WidgetTapIn and TapInDialog (GPL-3.0).
import 'dart:async';

import 'package:flutter/material.dart';

import '../../domain/metronome/rhythm.dart';
import '../../domain/metronome/tap_in.dart';
import '../../l10n/app_localizations.dart';
import '../../state/metronome_controller.dart';
import 'cycle_dialog.dart';
import 'metro_dialog.dart';

Future<void> editTapInDialog(
  BuildContext context,
  MetronomeController controller,
  TapInPanel panel,
) async {
  final l = AppLocalizations.of(context)!;
  var autoStart = panel.effect.autoStart;
  final taps = await showMetroDialog<int>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (context, setState) => CycleDialog(
        keyPrefix: 'tap-in',
        icon: 'touch_triple_24px',
        title: l.metroTapIn,
        label: l.metroPlayAfterTaps,
        initial: panel.effect.taps,
        maxCycles: TapIn.maxTaps,
        showCount: autoStart,
        autofocus: true,
        controls: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l.metroTapAutoStart,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
              Semantics(
                label: l.metroTapAutoStart,
                child: Switch(
                  key: const Key('tap-in-auto-start'),
                  value: autoStart,
                  onChanged: (v) => setState(() => autoStart = v),
                ),
              ),
            ],
          ),
        ),
        onConfirm: (value) => Navigator.pop(ctx, value),
      ),
    ),
  );
  if (context.mounted && taps != null) {
    controller.editTapIn(panel, autoStart: autoStart, taps: taps);
  }
}

class TapInCard extends StatefulWidget {
  const TapInCard({
    super.key,
    required this.controller,
    required this.panel,
    required this.menu,
  });

  final MetronomeController controller;
  final TapInPanel panel;
  final Widget menu;

  @override
  State<TapInCard> createState() => _TapInCardState();
}

class _TapInCardState extends State<TapInCard> {
  final _taps = TapTempo();
  final _clock = Stopwatch()..start();
  Timer? _timeout;
  bool _pressed = false;
  bool _startedPaused = false;

  @override
  void dispose() {
    _timeout?.cancel();
    widget.controller.cancelTapIn(widget.panel);
    super.dispose();
  }

  void _press(int micros) {
    if (_taps.ignores(micros)) return;
    final c = widget.controller;
    final effect = widget.panel.effect;
    final tempo = c.tempo;
    final dt = _taps.add(micros, tempo);
    if (dt == null) {
      c.cancelTapIn(widget.panel);
      _startedPaused = !c.playing;
    } else {
      c.setTempo(tempo.change(bpm: 60000000 / dt), syncMicros: dt);
    }

    if (_startedPaused && effect.autoStart && !c.playing) {
      if (_taps.total == effect.taps) {
        c.togglePlay();
      } else if (_taps.total == effect.taps - 1) {
        c.prepareTapIn(widget.panel);
      }
    }
    _timeout?.cancel();
    final ms = dt == null ? (60000 / tempo.min).round() * 3 ~/ 2 : dt ~/ 650;
    _timeout = Timer(Duration(milliseconds: ms), () {
      c.cancelTapIn(widget.panel);
      setState(_taps.reset);
    });
    setState(() {});
  }

  String _label(AppLocalizations l) {
    final effect = widget.panel.effect;
    final count = _taps.total;
    if (count == 0) {
      return effect.autoStart && !widget.controller.playing
          ? l.metroPlayAfterNTaps(effect.taps)
          : l.metroTapIn;
    }
    if (!_startedPaused || !effect.autoStart) return l.metroTapCount(count);
    final remaining = effect.taps - count;
    return remaining > 0
        ? l.metroPlayAfterNTaps(remaining)
        : l.metroTapAccuracy(-remaining);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.tertiary,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // The menu is a sibling so opening it never registers a tap.
          Listener(
            onPointerDown: (event) {
              _pressed = true;
              _press(event.timeStamp.inMicroseconds);
            },
            child: InkWell(
              key: Key(widget.panel.storageKey),
              onTapCancel: () => _pressed = false,
              onTap: () {
                // Keyboard and accessibility activation have no pointer down.
                if (!_pressed) _press(_clock.elapsedMicroseconds);
                _pressed = false;
              },
              child: Container(
                constraints: const BoxConstraints(minHeight: 64),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(
                  horizontal: 48,
                  vertical: 8,
                ),
                child: Text(
                  _label(AppLocalizations.of(context)!),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onTertiary,
                  ),
                ),
              ),
            ),
          ),
          Positioned(right: 0, top: 0, child: widget.menu),
        ],
      ),
    );
  }
}
