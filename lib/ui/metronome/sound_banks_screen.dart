// Adapted from Metronome SoundBankScreen and EditableList (GPL-3.0).
import 'dart:async';

import 'package:flutter/material.dart';

import '../../domain/metronome/sound_bank.dart';
import '../../l10n/app_localizations.dart';
import '../../state/metronome_controller.dart';
import '../../state/sound_library.dart';
import 'metro_icon.dart';
import 'sound_bank_editor.dart';

extension BankLabel on SoundBank {
  String label(AppLocalizations l) => switch (id) {
    -1 => l.metroPercussion,
    -2 => l.metroSineWaves,
    _ => name,
  };
}

class SoundBankPreference extends StatelessWidget {
  const SoundBankPreference(this.controller, {super.key});
  final MetronomeController controller;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final library = controller.sounds;
    return ListenableBuilder(
      listenable: library,
      builder: (context, _) => ListTile(
        key: const Key('sound-banks'),
        leading: const MetroIcon('library_music_24px'),
        title: Text(l.metroSounds),
        subtitle: Text(
          library.active.label(l),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        onTap: () => Navigator.push<void>(
          context,
          MaterialPageRoute(
            builder: (_) => ScaffoldMessenger(
              child: SoundBanksScreen(controller: controller),
            ),
          ),
        ),
      ),
    );
  }
}

class SoundBanksScreen extends StatefulWidget {
  const SoundBanksScreen({super.key, required this.controller});
  final MetronomeController controller;
  @override
  State<SoundBanksScreen> createState() => _SoundBanksScreenState();
}

enum _Action { edit, copy, delete }

class _SoundBanksScreenState extends State<SoundBanksScreen> {
  final _selected = <int>{};
  final _scroll = ScrollController();
  SoundLibrary get library => widget.controller.sounds;

  @override
  void dispose() {
    _scroll.dispose();
    unawaited(library.releaseUnused());
    super.dispose();
  }

  void _toggle(int id) {
    setState(() {
      if (!_selected.remove(id)) _selected.add(id);
    });
  }

  void _move(int step) {
    if (library.move(_selected, step) == null || !_scroll.hasClients) return;
    final target = (_scroll.offset + 72 * step).clamp(
      0.0,
      _scroll.position.maxScrollExtent,
    );
    _scroll.animateTo(
      target.toDouble(),
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }

  void _delete(Set<int> ids) {
    final deletion = library.delete(ids);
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
            if (mounted) library.undo(deletion);
          },
        ),
      ),
    );
  }

  Future<void> _edit([SoundBank? bank, bool copy = false]) async {
    final l = AppLocalizations.of(context)!;
    final name = bank?.label(l) ?? '';
    final saved = await Navigator.push<SoundBank>(
      context,
      MaterialPageRoute(
        builder: (_) => SoundBankEditor(
          controller: widget.controller,
          initial: bank ?? SoundBank.percussion,
          title: copy ? '$name (${l.metroCopyNoun})' : name,
          editId: copy ? null : bank?.id,
        ),
      ),
    );
    if (!mounted || saved == null) return;
    setState(_selected.clear);
    if (saved.id != bank?.id && _scroll.hasClients) {
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final material = MaterialLocalizations.of(context);
    final selecting = _selected.isNotEmpty;
    return ListenableBuilder(
      listenable: library,
      builder: (context, _) {
        final custom = library.custom;
        return PopScope(
          canPop: !selecting,
          onPopInvokedWithResult: (popped, _) {
            if (!popped && selecting) setState(_selected.clear);
          },
          child: Scaffold(
            appBar: AppBar(
              toolbarHeight: 64,
              titleSpacing: 0,
              title: Text(
                selecting ? _selected.length.toString() : l.metroSounds,
              ),
              leading: IconButton(
                key: const Key('banks-back'),
                icon: MetroIcon(selecting ? 'close_24px' : 'arrow_back_24px'),
                tooltip: selecting
                    ? material.closeButtonTooltip
                    : material.backButtonTooltip,
                onPressed: () {
                  if (selecting) {
                    setState(_selected.clear);
                  } else {
                    Navigator.pop(context);
                  }
                },
              ),
              actions: [
                if (selecting) ...[
                  IconButton(
                    key: const Key('banks-up'),
                    tooltip: l.metroMoveUp,
                    onPressed: () => _move(-1),
                    icon: const MetroIcon('keyboard_arrow_up_24px'),
                  ),
                  IconButton(
                    key: const Key('banks-down'),
                    tooltip: l.metroMoveDown,
                    onPressed: () => _move(1),
                    icon: const MetroIcon('keyboard_arrow_down_24px'),
                  ),
                ],
                PopupMenuButton<bool>(
                  position: PopupMenuPosition.under,
                  tooltip: metroMenuTooltip(context, l.metroSounds),
                  key: const Key('banks-menu'),
                  icon: const MetroIcon('more_vert_24px'),
                  onSelected: (_) => _delete(
                    selecting ? _selected : custom.map((b) => b.id).toSet(),
                  ),
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: true,
                      child: _BankMenuLabel('delete_24px', l.deleteItems),
                    ),
                  ],
                ),
              ],
            ),
            floatingActionButton: FloatingActionButton(
              key: const Key('bank-new'),
              tooltip: l.metroCreateBank,
              onPressed: () => _edit(),
              child: const MetroIcon('add_24px'),
            ),
            body: SafeArea(
              child: ListView(
                controller: _scroll,
                padding: const EdgeInsets.only(bottom: 96),
                children: [
                  if (library.saveFailed || library.missing.isNotEmpty)
                    ListTile(
                      textColor: Theme.of(context).colorScheme.error,
                      title: Text(
                        library.saveFailed
                            ? l.metroSaveError
                            : l.metroSoundFailed,
                      ),
                      subtitle: library.missing.isEmpty
                          ? null
                          : Text(
                              library.missing
                                  .map((slot) => slot.label(l))
                                  .join(', '),
                            ),
                    ),
                  if (custom.isNotEmpty) ...[
                    _heading(l.customItem, false, library.customExpanded),
                    if (library.customExpanded)
                      for (final bank in custom) _row(bank, l),
                    _heading(l.predefinedItems, true, library.defaultsExpanded),
                  ],
                  if (custom.isEmpty || library.defaultsExpanded)
                    for (final bank in SoundBank.defaults) _row(bank, l),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _heading(String title, bool predefined, bool expanded) => ListTile(
    key: Key(predefined ? 'banks-defaults' : 'banks-custom'),
    title: Text(
      title,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        color: Theme.of(context).colorScheme.primary,
      ),
    ),
    trailing: MetroIcon(
      expanded ? 'keyboard_arrow_up_24px' : 'keyboard_arrow_down_24px',
    ),
    onTap: () => library.expand(predefined: predefined),
  );

  Widget _row(SoundBank bank, AppLocalizations l) {
    final colors = Theme.of(context).colorScheme;
    final selected = _selected.contains(bank.id);
    final active = library.active.id == bank.id;
    final name = bank.label(l);
    final color = active ? colors.onSecondaryContainer : colors.onSurface;
    final key = 'bank-${bank.id}';
    return Material(
      key: ValueKey(bank.id),
      color: active ? colors.secondaryContainer : colors.surface,
      child: Semantics(
        selected: selected || active,
        child: ListTile(
          key: Key(key),
          minTileHeight: 72,
          textColor: color,
          iconColor: color,
          leading: SizedBox.square(
            dimension: 40,
            child: selected
                ? const Center(child: MetroIcon('check_circle_24px', size: 32))
                : DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: color),
                    ),
                    child: Center(
                      child: Text(
                        name.characters.firstOrNull ?? '',
                        style: TextStyle(fontSize: 18, color: color),
                      ),
                    ),
                  ),
          ),
          title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
          onTap: () {
            if (_selected.isEmpty) {
              library.select(bank.id);
            } else if (!bank.predefined) {
              _toggle(bank.id);
            }
          },
          onLongPress: bank.predefined ? null : () => _toggle(bank.id),
          trailing: bank.predefined
              ? IconButton(
                  key: Key('$key-copy'),
                  tooltip: l.copy,
                  icon: const MetroIcon('ic_copy'),
                  onPressed: () => _edit(bank, true),
                )
              : PopupMenuButton<_Action>(
                  position: PopupMenuPosition.under,
                  tooltip: metroMenuTooltip(context, name),
                  key: Key('$key-menu'),
                  icon: const MetroIcon('more_vert_24px'),
                  onSelected: (action) {
                    switch (action) {
                      case _Action.edit:
                        _edit(bank);
                      case _Action.copy:
                        _edit(bank, true);
                      case _Action.delete:
                        _delete({bank.id});
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: _Action.edit,
                      child: _BankMenuLabel('edit_24px', l.edit),
                    ),
                    PopupMenuItem(
                      value: _Action.copy,
                      child: _BankMenuLabel('ic_copy', l.copy),
                    ),
                    const PopupMenuDivider(),
                    PopupMenuItem(
                      value: _Action.delete,
                      child: _BankMenuLabel('delete_24px', l.delete),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _BankMenuLabel extends StatelessWidget {
  const _BankMenuLabel(this.icon, this.text);
  final String icon, text;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      MetroIcon(icon),
      const SizedBox(width: 12),
      Flexible(child: Text(text)),
    ],
  );
}
