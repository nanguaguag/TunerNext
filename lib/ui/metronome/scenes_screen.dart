// Adapted from Metronome ScenesScreen, SingleScene and SceneControls (GPL-3.0).
import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/share/share_helper.dart';
import '../../data/scene_files.dart';
import '../../domain/metronome/scene.dart';
import '../../domain/metronome/scene_io.dart';
import '../../l10n/app_localizations.dart';
import '../../state/metronome_controller.dart';
import 'metro_icon.dart';
import 'note_staff.dart';
import 'scene_name.dart';
import 'tempo_dialogs.dart';
import 'tick_bar.dart';

void openScenes(
  BuildContext context,
  MetronomeController controller, {
  int imported = 0,
}) {
  // Cold and warm Android file intents use the same library as manual imports.
  final key = GlobalObjectKey<_ScenesScreenState>(controller);
  final existing = key.currentState;
  if (existing != null) {
    if (imported > 0) existing._imported(imported);
    return;
  }
  if (imported > 0 && ModalRoute.of(context)?.isCurrent == false) {
    // Keep a pending edit on screen. Selecting a different scene behind a
    // rhythm draft would let that draft overwrite the newly selected score.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context)!.metroLoadScenes(imported)),
      ),
    );
    return;
  }
  unawaited(
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        settings: const RouteSettings(name: '/metronome/scenes'),
        builder: (_) => ScaffoldMessenger(
          child: ScenesScreen(
            key: key,
            controller: controller,
            imported: imported,
          ),
        ),
      ),
    ),
  );
}

class ScenesScreen extends StatefulWidget {
  const ScenesScreen({
    super.key,
    required this.controller,
    this.files = const SceneFiles(),
    this.imported = 0,
  });
  final SceneFiles files;
  final int imported;
  final MetronomeController controller;
  static BuildContext? contextFor(MetronomeController controller) =>
      GlobalObjectKey<_ScenesScreenState>(controller).currentContext;
  @override
  State<ScenesScreen> createState() => _ScenesScreenState();
}

enum _Action { delete, share, save, load, view }

enum _ItemAction { edit, copy, delete }

class _ScenesScreenState extends State<ScenesScreen> {
  final _scroll = ScrollController();
  final _selected = <int>{};
  void _toggle(int id) {
    setState(() {
      if (!_selected.remove(id)) _selected.add(id);
    });
  }

  List<PracticeScene> get _targets => c.scenes
      .where((s) => _selected.isEmpty || _selected.contains(s.id))
      .toList();

  void _move(int direction) {
    final index = c.moveScenes(_selected, direction);
    if (index != null) _reveal(index);
  }

  void _delete(Set<int> ids) {
    final deletion = c.deleteScenes(ids);
    if (deletion.removed.isEmpty) return;
    setState(_selected.clear);
    final l = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l.itemsDeleted(deletion.removed.length)),
        duration: const Duration(seconds: 8),
        persist: false,
        action: SnackBarAction(
          label: l.undo,
          onPressed: () {
            if (!mounted) return;
            c.undoSceneDeletion(deletion);
            _reveal(deletion.removed.first.$1);
          },
        ),
      ),
    );
  }

  Future<void> _itemAction(PracticeScene scene, _ItemAction action) async {
    if (action == _ItemAction.delete) {
      _delete({scene.id});
      return;
    }
    final copy = action == _ItemAction.copy;
    final title = await showSceneName(
      context,
      copy ? SceneNameAction.copy : SceneNameAction.edit,
      scene.title,
    );
    if (!mounted || title == null) return;
    c.renameScene(scene.id, title, copy: copy);
    if (copy) _reveal(c.scenes.indexWhere((s) => s.id == scene.id) + 1);
  }

  @override
  void initState() {
    super.initState();
    if (widget.imported > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _imported(widget.imported);
      });
    }
  }

  void _message(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _imported(int count) {
    setState(_selected.clear);
    _reveal(c.scenes.length - count);
    _message(AppLocalizations.of(context)!.metroLoadScenes(count));
  }

  Future<void> _load() async {
    final l = AppLocalizations.of(context)!;
    var name = 'metronome.txt';
    try {
      final file = await widget.files.pick();
      if (!mounted || file == null) return;
      name = file.name;
      final text = utf8.decode(file.bytes);
      final scenes = text.trim().isEmpty
          ? <PracticeScene>[]
          : SceneIO.deserialize(text);
      if (scenes.isEmpty) {
        _message(l.fileEmpty(name));
        return;
      }
      c.appendScenes(scenes);
      _imported(scenes.length);
      await c.flush();
    } catch (_) {
      if (mounted) _message(l.fileInvalid(name));
    }
  }

  Future<void> _save({required bool share}) async {
    final l = AppLocalizations.of(context)!;
    final items = _targets;
    if (items.isEmpty) {
      _message(share ? l.metroNoScenesToShare : l.metroNoScenesToSave);
      return;
    }
    try {
      final text = SceneIO.serialize(items);
      if (share) {
        final result = await widget.files.share(text);
        if (!mounted || result.status == ShareStatus.cancelled) return;
        if (result.status == ShareStatus.savedFallback) {
          final file =
              result.savedUri?.pathSegments.lastOrNull?.split('/').last ??
              result.fileName ??
              'metronome-scenes.txt';
          _message(l.databaseNumSaved(items.length, file));
        } else if (result.status != ShareStatus.shared) {
          _message(l.failedToShare(result.errorMessage ?? l.metroScenes));
          return;
        }
      } else {
        final uri = await widget.files.write(text);
        if (!mounted || uri == null) return;
        final file =
            uri.pathSegments.lastOrNull?.split('/').last ?? 'metronome.txt';
        _message(l.databaseNumSaved(items.length, file));
      }
      setState(_selected.clear);
    } catch (error) {
      if (mounted) {
        _message(
          share ? l.failedToShare(error.toString()) : l.metroSceneWriteFailed,
        );
      }
    }
  }

  void _action(_Action action) {
    switch (action) {
      case _Action.delete:
        _delete(_targets.map((s) => s.id).toSet());
      case _Action.share:
        _save(share: true);
      case _Action.save:
        _save(share: false);
      case _Action.load:
        _load();
      case _Action.view:
        c.toggleSceneView();
    }
  }

  MetronomeController get c => widget.controller;
  double get _extent => c.compactScenes ? 56 : 72;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _reveal(int index) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients || index < 0) return;
      final pos = _scroll.position;
      final top = index * _extent;
      final bottom = top + _extent;
      if (top >= pos.pixels && bottom <= pos.pixels + pos.viewportDimension) {
        return;
      }
      final target = top < pos.pixels ? top : bottom - pos.viewportDimension;
      _scroll.animateTo(
        target.clamp(0, pos.maxScrollExtent).toDouble(),
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  void _step(int direction) {
    final target = c.sceneIndex + direction;
    c.selectScene(c.scenes[target].id);
    _reveal(target);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (context, _) {
      final l = AppLocalizations.of(context)!;
      final scenes = c.scenes;
      final active = c.sceneModified ? null : c.activeScene?.id;
      final index = c.sceneIndex;
      final selecting = _selected.isNotEmpty;
      return PopScope(
        canPop: !selecting,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && selecting) setState(_selected.clear);
        },
        child: Scaffold(
          appBar: AppBar(
            toolbarHeight: 64,
            titleSpacing: 0,
            leading: IconButton(
              key: const Key('scenes-back'),
              tooltip: selecting
                  ? MaterialLocalizations.of(context).closeButtonTooltip
                  : MaterialLocalizations.of(context).backButtonTooltip,
              icon: MetroIcon(selecting ? 'close_24px' : 'arrow_back_24px'),
              onPressed: () {
                if (selecting) {
                  setState(_selected.clear);
                } else {
                  Navigator.pop(context);
                }
              },
            ),
            title: Text(
              selecting ? _selected.length.toString() : l.metroScenes,
            ),
            actions: [
              if (selecting) ...[
                IconButton(
                  key: const Key('scenes-up'),
                  tooltip: l.metroMoveUp,
                  onPressed: () => _move(-1),
                  icon: const MetroIcon('keyboard_arrow_up_24px'),
                ),
                IconButton(
                  key: const Key('scenes-down'),
                  tooltip: l.metroMoveDown,
                  onPressed: () => _move(1),
                  icon: const MetroIcon('keyboard_arrow_down_24px'),
                ),
              ],
              PopupMenuButton<_Action>(
                position: PopupMenuPosition.under,
                tooltip: metroMenuTooltip(context, l.metroScenes),
                key: const Key('scenes-menu'),
                icon: const MetroIcon('more_vert_24px'),
                onSelected: _action,
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: _Action.delete,
                    child: _MenuLabel('delete_24px', l.deleteItems),
                  ),
                  const PopupMenuDivider(),
                  PopupMenuItem(
                    value: _Action.share,
                    child: _MenuLabel('share_24px', l.metroShareScenes),
                  ),
                  PopupMenuItem(
                    value: _Action.save,
                    child: _MenuLabel('ic_archive', l.metroExportScenes),
                  ),
                  PopupMenuItem(
                    value: _Action.load,
                    child: _MenuLabel('ic_unarchive', l.metroImportScenes),
                  ),
                  const PopupMenuDivider(),
                  PopupMenuItem(
                    value: _Action.view,
                    child: _MenuLabel(
                      c.compactScenes ? 'ic_maximize' : 'ic_minimize',
                      c.compactScenes
                          ? l.metroDetailedView
                          : l.metroCompactView,
                    ),
                  ),
                ],
              ),
            ],
          ),
          body: SafeArea(
            bottom: false,
            child: scenes.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Center(
                      heightFactor: 1,
                      child: Text(
                        l.metroNoScenes,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
                  )
                : ListView.builder(
                    controller: _scroll,
                    itemExtent: _extent,
                    itemCount: scenes.length,
                    itemBuilder: (context, i) {
                      final scene = scenes[i];
                      return _SceneRow(
                        key: ValueKey(scene.id),
                        scene: scene,
                        index: i,
                        active: scene.id == active,
                        controller: c,
                        selected: selecting
                            ? _selected.contains(scene.id)
                            : null,
                        onTap: () => selecting
                            ? _toggle(scene.id)
                            : c.selectScene(scene.id),
                        onSelect: () => _toggle(scene.id),
                        onAction: (action) => _itemAction(scene, action),
                      );
                    },
                  ),
          ),
          bottomNavigationBar: SafeArea(
            top: false,
            minimum: const EdgeInsets.symmetric(horizontal: 8),
            child: _SceneControls(
              controller: c,
              previous: index > 0 ? () => _step(-1) : null,
              next: index >= 0 && index + 1 < scenes.length
                  ? () => _step(1)
                  : null,
            ),
          ),
        ),
      );
    },
  );
}

class _MenuLabel extends StatelessWidget {
  const _MenuLabel(this.icon, this.label);
  final String icon, label;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      MetroIcon(icon),
      const SizedBox(width: 12),
      Flexible(child: Text(label)),
    ],
  );
}

class _SceneRow extends StatelessWidget {
  const _SceneRow({
    super.key,
    required this.scene,
    required this.index,
    required this.active,
    required this.selected,
    required this.onSelect,
    required this.onAction,
    required this.controller,
    required this.onTap,
  });
  final PracticeScene scene;
  final int index;
  final bool active;
  final bool? selected;
  final VoidCallback onSelect;
  final ValueChanged<_ItemAction> onAction;
  final MetronomeController controller;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final style = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context)!;
    final compact = controller.compactScenes;
    final saved = scene.snapshot;
    final variant = active
        ? colors.onSecondaryContainer
        : colors.onSurfaceVariant;
    final bpm = '${tempoText(context, saved.bpm)} bpm';
    final spokenTempo = '${saved.beat.spoken(l, saved.beatTuplet)}, $bpm';
    return Material(
      color: active ? colors.secondaryContainer : colors.surface,
      child: Semantics(
        key: Key('scene-${scene.id}'),
        selected: active,
        checked: selected,
        child: InkWell(
          onTap: onTap,
          onLongPress: onSelect,
          child: Column(
            children: [
              Expanded(
                child: Row(
                  children: [
                    const SizedBox(width: 16),
                    if (selected == true)
                      MetroIcon(
                        'check_circle_24px',
                        key: Key('selected-${scene.id}'),
                        color: variant,
                      )
                    else
                      SizedBox(
                        width: 24,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Text(
                            '${index + 1}.',
                            style: style.labelLarge?.copyWith(fontSize: 15),
                          ),
                        ),
                      ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(
                          start: 8,
                          end: 16,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                scene.title,
                                key: active ? const Key('scene-active') : null,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: style.bodyLarge?.copyWith(fontSize: 18),
                              ),
                            ),
                            if (!compact)
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      ExcludeSemantics(
                                        child: IconTheme(
                                          data: IconThemeData(color: variant),
                                          child: BeatIcon(
                                            saved.beat,
                                            saved.beatTuplet,
                                            size: 21,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        '= $bpm',
                                        semanticsLabel: spokenTempo,
                                        style: style.bodyMedium?.copyWith(
                                          color: variant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (compact)
                      Text(
                        bpm,
                        semanticsLabel: spokenTempo,
                        style: style.labelSmall?.copyWith(
                          fontSize: 12,
                          color: variant,
                        ),
                      )
                    else
                      Expanded(
                        child: _SceneStaff(
                          scene: scene,
                          controller: controller,
                          showMarker: active && controller.playing,
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: PopupMenuButton<_ItemAction>(
                        position: PopupMenuPosition.under,
                        tooltip: metroMenuTooltip(context, scene.title),
                        key: Key('scene-${scene.id}-menu'),
                        icon: MetroIcon('more_vert_24px', color: variant),
                        onSelected: onAction,
                        itemBuilder: (_) => [
                          PopupMenuItem(
                            value: _ItemAction.edit,
                            child: _MenuLabel('edit_24px', l.edit),
                          ),
                          PopupMenuItem(
                            value: _ItemAction.copy,
                            child: _MenuLabel('ic_copy', l.copy),
                          ),
                          const PopupMenuDivider(),
                          PopupMenuItem(
                            value: _ItemAction.delete,
                            child: _MenuLabel('delete_24px', l.delete),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _SceneStaff extends StatelessWidget {
  const _SceneStaff({
    required this.scene,
    required this.controller,
    required this.showMarker,
  });
  final PracticeScene scene;
  final MetronomeController controller;
  final bool showMarker;
  @override
  Widget build(BuildContext context) {
    final rhythm = scene.snapshot.rhythm;
    final columns = rhythm.ticks.length;
    // SingleScene reserves 4 dp above and below a 70 dp staff. Each line
    // includes tuplet space and shares the remainder after the play marker.
    final font = Theme.of(context).textTheme.bodySmall?.fontSize ?? 12;
    final height = math.min(
      3.5 * MediaQuery.textScalerOf(context).scale(font),
      (showMarker ? 52.0 : 62.0) / rhythm.lines.length / 1.18,
    );
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < rhythm.lines.length; i++)
          NoteStaff(
            notes: rhythm.lines[i],
            columns: rhythm.columns[i],
            columnCount: columns,
            height: height,
          ),
        if (showMarker)
          SizedBox(
            height: 10,
            child: ValueListenableBuilder(
              valueListenable: controller.position,
              builder: (context, head, _) => head == null
                  ? const SizedBox.shrink()
                  : Align(
                      alignment: Alignment(
                        (head.column + .5) * 2 / columns - 1,
                        0,
                      ),
                      child: MetroIcon(
                        'ic_note_position_indicator',
                        key: const Key('scene-position'),
                        size: 8,
                        width: 12,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
            ),
          ),
      ],
    );
  }
}

class _SceneControls extends StatelessWidget {
  const _SceneControls({
    required this.controller,
    required this.previous,
    required this.next,
  });
  final MetronomeController controller;
  final VoidCallback? previous, next;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final style = controller.sceneStyle ?? controller.style;
    Widget button(String key, String icon, String label, VoidCallback? onTap) =>
        Expanded(
          child: IconButton(
            key: Key('scene-$key'),
            tooltip: label,
            onPressed: onTap,
            icon: MetroIcon(icon),
          ),
        );
    return Material(
      color: colors.primaryContainer,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 72,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      button(
                        'previous',
                        'ic_skip_previous',
                        l.metroPreviousScene,
                        previous,
                      ),
                      button(
                        'play',
                        controller.playing ? 'ic_pause' : 'play_arrow_24px',
                        controller.playing ? l.pauseAction : l.playAction,
                        controller.togglePlay,
                      ),
                      button('next', 'ic_skip_next', l.metroNextScene, next),
                    ],
                  ),
                ),
                Align(
                  alignment: AlignmentDirectional.topEnd,
                  child: PopupMenuButton<bool>(
                    position: PopupMenuPosition.under,
                    tooltip: metroMenuTooltip(
                      context,
                      l.metroTickVisualization,
                    ),
                    key: const Key('scene-controls-menu'),
                    icon: const MetroIcon('more_vert_24px'),
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: true,
                        child: _MenuLabel('ic_flash', l.metroTickVisualization),
                      ),
                    ],
                    onSelected: (_) =>
                        showTickStyle(context, controller, scenes: true),
                  ),
                ),
              ],
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 150),
            child: controller.playing && style != TickStyle.off
                ? SizedBox(
                    key: const Key('scene-ticks'),
                    width: double.infinity,
                    height: 16,
                    child: CustomPaint(
                      painter: TickBarPainter(
                        controller.position,
                        style,
                        controller.tempo.bpm,
                        colors.primary,
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
