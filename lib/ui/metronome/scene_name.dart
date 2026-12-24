// Adapted from Metronome SceneNameDialog (GPL-3.0).
import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../state/metronome_controller.dart';
import 'metro_dialog.dart';
import 'metro_icon.dart';

enum SceneNameAction { save, edit, copy }

Future<void> saveNewScene(
  BuildContext context,
  MetronomeController controller,
) async {
  // Capture the current tempo before the naming dialog, even while playing.
  final snapshot = controller.snapshot();
  final name = await showSceneName(
    context,
    SceneNameAction.save,
    controller.activeScene?.title ?? '',
  );
  if (context.mounted && name != null) controller.saveScene(name, snapshot);
}

Future<String?> showSceneName(
  BuildContext context,
  SceneNameAction action,
  String name,
) => showMetroDialog<String>(
  context: context,
  builder: (_) => _NameDialog(action, name),
);

class _NameDialog extends StatefulWidget {
  const _NameDialog(this.action, this.name);
  final SceneNameAction action;
  final String name;
  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final name = TextEditingController.fromValue(
    TextEditingValue(
      text: widget.name,
      selection: TextSelection.collapsed(offset: widget.name.length),
    ),
  );

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final (title, icon) = switch (widget.action) {
      SceneNameAction.save => (l.metroSaveScene, 'ic_save'),
      SceneNameAction.edit => (l.metroEditScene, 'edit_24px'),
      SceneNameAction.copy => (l.metroCopyScene, 'ic_copy'),
    };
    final compact =
        MediaQuery.sizeOf(context).height -
            MediaQuery.viewInsetsOf(context).bottom <
        240;
    void save() => Navigator.pop(context, name.text);
    return AlertDialog(
      scrollable: true,
      insetPadding: compact ? const EdgeInsets.symmetric(horizontal: 24) : null,
      actionsPadding: compact
          ? const EdgeInsets.symmetric(horizontal: 16)
          : null,
      title: Text(title),
      icon: MetroIcon(icon),
      content: TextField(
        key: const Key('scene-name'),
        controller: name,
        autofocus: true,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => save(),
        decoration: InputDecoration(
          filled: true,
          labelText: l.metroSceneName,
          suffixIcon: IconButton(
            key: const Key('scene-name-clear'),
            tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
            icon: const MetroIcon('clear_24px'),
            onPressed: name.clear,
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        TextButton(
          key: const Key('scene-name-save'),
          onPressed: save,
          child: Text(l.save),
        ),
      ],
    );
  }
}
