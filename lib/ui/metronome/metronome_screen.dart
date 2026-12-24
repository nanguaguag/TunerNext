import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../domain/metronome/rhythm.dart';
import '../../l10n/app_localizations.dart';
import '../../state/metronome_controller.dart';
import 'add_effect.dart';
import 'metro_icon.dart';
import 'metronome_settings.dart';
import 'note_staff.dart';
import 'random_mute.dart';
import 'rhythm_editor.dart';
import 'scene_name.dart';
import 'scenes_screen.dart';
import 'speed_effect.dart';
import 'speed_wheel.dart';
import 'stop_playback.dart';
import 'stopwatch_effect.dart';
import 'tap_in.dart';
import 'tempo_dialogs.dart';
import 'tick_bar.dart';
import 'volume_effect.dart';

class MetronomeScreen extends StatelessWidget {
  const MetronomeScreen({super.key, required this.controller});
  final MetronomeController controller;

  Future<void> _edit(BuildContext context) async {
    final saved = await Navigator.push<Rhythm>(
      context,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) =>
            ScaffoldMessenger(child: RhythmEditor(controller: controller)),
      ),
    );
    if (context.mounted) controller.finishEdit(saved);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        title: Text(l.metroAppName),
        actions: [
          IconButton(
            tooltip: l.settings,
            icon: const MetroIcon('settings_24px'),
            onPressed: () => Navigator.push<void>(
              context,
              MaterialPageRoute(
                builder: (_) => TempoSettings(controller: controller),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final wide =
                MediaQuery.orientationOf(context) == Orientation.landscape;
            final panels = [
              for (final panel in controller.displayPanels)
                Padding(
                  key: ValueKey(panel),
                  padding: const EdgeInsets.only(bottom: 4),
                  child: _panel(context, panel),
                ),
              AddEffectButton(controller: controller),
            ];
            return ListView(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              children: [
                if (controller.failure != null)
                  ListTile(
                    textColor: Theme.of(context).colorScheme.error,
                    title: Text(
                      controller.failure == MetroFailure.playback
                          ? l.metroPlaybackError
                          : l.metroSaveError,
                    ),
                  ),
                _PanelLayout(wide: wide, children: panels),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _panel(BuildContext context, PracticePanel panel) {
    final l = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final small = controller.collapsed.contains(panel);
    final play = panel == MetroPanel.play;
    final speed = panel == MetroPanel.speed;
    final solid =
        play && (!controller.playing || controller.style == TickStyle.off);
    final menu = _PanelMenu(
      panel: panel,
      controller: controller,
      color: panel is TapInPanel
          ? colors.onTertiary
          : solid
          ? colors.onPrimary
          : colors.onSurface,
    );
    if (panel == ScenePanel.library) {
      final active = controller.activeScene;
      final modified = controller.sceneModified;
      return Material(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: const Key('scene-library'),
          onTap: () => openScenes(context, controller),
          child: SizedBox(
            height: 64,
            child: Padding(
              padding: const EdgeInsets.only(left: 16, bottom: 16),
              child: Row(
                children: [
                  if (active == null) ...[
                    Expanded(
                      child: Text(
                        l.metroScene,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
                    IconButton(
                      key: const Key('scene-save'),
                      tooltip: l.metroSaveScene,
                      onPressed: () => saveNewScene(context, controller),
                      icon: const MetroIcon('ic_save'),
                    ),
                  ] else ...[
                    Text(
                      '${l.metroScene}: ',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    Expanded(
                      child: Text(
                        '${active.title}${modified ? " *" : ""}',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontStyle: modified ? FontStyle.italic : null,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    menu,
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    }
    if (panel is TapInPanel) {
      return TapInCard(
        key: ValueKey((
          panel.effect,
          controller.tapSession,
          controller.tempo.min,
          controller.tempo.max,
        )),
        controller: controller,
        panel: panel,
        menu: menu,
      );
    }
    if (panel is MutePanel) {
      return RandomMuteCard(controller: controller, panel: panel, menu: menu);
    }
    if (panel is VolumePanel) {
      return VolumeCard(controller: controller, panel: panel, menu: menu);
    }
    if (panel is SpeedPanel) {
      return SpeedEffectCard(controller: controller, panel: panel, menu: menu);
    }
    if (panel is StopPanel) {
      return StopPlaybackCard(controller: controller, panel: panel, menu: menu);
    }
    if (panel is StopwatchPanel) {
      return StopwatchCard(controller: controller, panel: panel, menu: menu);
    }
    return Material(
      color: solid ? colors.primary : colors.surfaceContainer,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          if (play)
            SizedBox(
              height: 64,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (!solid)
                    Positioned.fill(
                      child: CustomPaint(
                        painter: TickBarPainter(
                          controller.position,
                          controller.style,
                          controller.tempo.bpm,
                          colors.primary,
                        ),
                      ),
                    ),
                  Positioned.fill(
                    child: Semantics(
                      button: true,
                      label: controller.playing ? l.pauseAction : l.playAction,
                      child: InkWell(
                        key: const Key('metro-play'),
                        onTap: controller.togglePlay,
                        child: Center(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color:
                                  solid || controller.style == TickStyle.blink
                                  ? Colors.transparent
                                  : colors.primary,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: MetroIcon(
                                controller.playing
                                    ? 'ic_pause'
                                    : 'play_arrow_24px',
                                color:
                                    !solid &&
                                        controller.style == TickStyle.blink
                                    ? colors.onSurface
                                    : colors.onPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            )
          else if (speed && !small)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
              child: SpeedControl(controller: controller),
            )
          else if (!speed)
            Semantics(
              container: true,
              label: l.metroRhythm,
              button: true,
              child: InkWell(
                key: const Key('edit-rhythm'),
                onTap: () => _edit(context),
                child: Padding(
                  padding: EdgeInsets.only(top: 48, bottom: small ? 0 : 16),
                  child: small
                      ? const SizedBox(width: double.infinity)
                      : RhythmPreview(
                          rhythm: controller.rhythm,
                          position: controller.position,
                        ),
                ),
              ),
            ),
          if (!play)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 48, 0),
              child: SizedBox(
                height: 48,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: speed && small
                      ? SpeedControl(controller: controller, compact: true)
                      : IgnorePointer(
                          child: Semantics(
                            container: speed,
                            header: speed,
                            excludeSemantics: !speed,
                            child: Text(
                              speed ? l.metroSpeed : l.metroRhythm,
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ),
                        ),
                ),
              ),
            ),
          Positioned(right: 0, top: 0, child: menu),
        ],
      ),
    );
  }
}

// Keep cards mounted when rotating with a dialog open. Reparenting them
// would discard the context that receives the result. In landscape, use
// the shorter column, as in WidgetManager.
class _PanelLayout extends MultiChildRenderObjectWidget {
  const _PanelLayout({required this.wide, required super.children});
  final bool wide;

  @override
  _RenderColumns createRenderObject(BuildContext context) =>
      _RenderColumns(wide);

  @override
  void updateRenderObject(BuildContext context, _RenderColumns renderObject) {
    renderObject.wide = wide;
  }
}

class _ColumnData extends ContainerBoxParentData<RenderBox> {}

class _RenderColumns extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ColumnData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ColumnData> {
  _RenderColumns(this._wide);

  bool _wide;
  set wide(bool value) {
    if (_wide == value) return;
    _wide = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ColumnData) {
      child.parentData = _ColumnData();
    }
  }

  @override
  void performLayout() {
    // Measure after SafeArea and list padding. Keep the speed wheel's
    // three rows of touch targets usable even in split-screen windows.
    final halfWidth = (constraints.maxWidth - 4) / 2;
    final twoColumns = _wide && halfWidth >= 270;
    final width = twoColumns ? halfWidth : constraints.maxWidth;
    final heights = [0.0, 0.0];
    for (var child = firstChild; child != null; child = childAfter(child)) {
      final column = !twoColumns || heights[0] <= heights[1] ? 0 : 1;
      child.layout(BoxConstraints.tightFor(width: width), parentUsesSize: true);
      final data = child.parentData! as _ColumnData;
      data.offset = Offset(column * (width + 4), heights[column]);
      heights[column] += child.size.height;
    }
    size = constraints.constrain(
      Size(constraints.maxWidth, math.max(heights[0], heights[1])),
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

enum _Action { detach, save, saveAs, options, delete, expand, up, down }

class _PanelMenu extends StatelessWidget {
  const _PanelMenu({
    required this.panel,
    required this.controller,
    required this.color,
  });
  final PracticePanel panel;
  final MetronomeController controller;
  final Color color;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final panel = this.panel;
    final small = controller.collapsed.contains(panel);
    final play = panel == MetroPanel.play;
    PopupMenuItem<_Action> item(_Action action, String icon, String text) =>
        PopupMenuItem(
          value: action,
          child: Row(
            children: [
              MetroIcon(icon),
              const SizedBox(width: 12),
              Flexible(child: Text(text)),
            ],
          ),
        );
    final target = switch (panel) {
      MetroPanel.play => controller.playing ? l.pauseAction : l.playAction,
      MetroPanel.speed => l.metroSpeed,
      MetroPanel.rhythm => l.metroRhythm,
      ScenePanel.library => l.metroScene,
      MutePanel() => l.metroRandomMute,
      VolumePanel() => l.metroVolume,
      SpeedPanel() => l.metroModifyBpm,
      StopPanel() => l.metroStopPlayback,
      TapInPanel() => l.metroTapIn,
      StopwatchPanel() => l.metroStopwatch,
    };
    return PopupMenuButton<_Action>(
      tooltip: metroMenuTooltip(context, target),
      position: PopupMenuPosition.under,
      key: Key('${panel.storageKey}-menu'),
      icon: MetroIcon('more_vert_24px', color: color),
      itemBuilder: (_) => [
        if (panel == ScenePanel.library && controller.activeScene != null) ...[
          item(_Action.detach, 'add_circle_24px', l.metroNewScene),
          item(_Action.save, 'ic_save', l.save),
          item(_Action.saveAs, 'ic_save_as', l.metroSaveAs),
          const PopupMenuDivider(),
        ],
        if (panel is TapInPanel) ...[
          item(_Action.options, 'settings_24px', l.settings),
          const PopupMenuDivider(),
        ],
        if (panel is EffectPanel) ...[
          item(_Action.delete, 'delete_24px', l.delete),
          const PopupMenuDivider(),
        ] else if (panel == MetroPanel.play || panel == MetroPanel.speed) ...[
          item(
            _Action.options,
            play ? 'ic_flash' : 'ic_sensitivity',
            play ? l.metroTickVisualization : l.metroSpeedChangingSensitivity,
          ),
          const PopupMenuDivider(),
        ],
        if (!play && panel is! TapInPanel && panel != ScenePanel.library)
          item(
            _Action.expand,
            small ? 'ic_maximize' : 'ic_minimize',
            small ? l.metroMaximize : l.metroMinimize,
          ),
        if (panel != controller.displayPanels.first)
          item(_Action.up, 'keyboard_arrow_up_24px', l.metroMoveUp),
        if (panel != controller.displayPanels.last)
          item(_Action.down, 'keyboard_arrow_down_24px', l.metroMoveDown),
      ],
      onSelected: (action) {
        switch (action) {
          case _Action.detach:
            controller.detachScene();
          case _Action.save:
            controller.overwriteScene();
          case _Action.saveAs:
            saveNewScene(context, controller);
          case _Action.delete:
            if (panel is EffectPanel) controller.deleteEffect(panel);
          case _Action.options:
            if (panel is TapInPanel) {
              editTapInDialog(context, controller, panel);
            } else if (play) {
              showTickStyle(context, controller);
            } else {
              showSensitivity(context, controller);
            }
          case _Action.expand:
            controller.toggleCollapsed(panel);
          case _Action.up:
            controller.move(panel, -1);
          case _Action.down:
            controller.move(panel, 1);
        }
      },
    );
  }
}
