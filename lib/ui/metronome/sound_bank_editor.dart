// Adapted from Metronome SoundBankEditor, SingleSound and dialogs (GPL-3.0).
import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/platform/platform_capabilities.dart';
import '../../data/sound_files.dart';
import '../../domain/metronome/rhythm.dart';
import '../../domain/metronome/sound_bank.dart';
import '../../l10n/app_localizations.dart';
import '../../state/metronome_controller.dart';
import 'metro_dialog.dart';
import 'metro_icon.dart';
import 'metro_slider.dart';
import 'tempo_dialogs.dart';

enum _Choice { file, builtIn, sine, mute, adjust }

class SoundBankEditor extends StatefulWidget {
  const SoundBankEditor({
    super.key,
    required this.controller,
    required this.initial,
    required this.title,
    required this.editId,
  });
  final MetronomeController controller;
  final SoundBank initial;
  final String title;
  final int? editId;
  @override
  State<SoundBankEditor> createState() => _SoundBankEditorState();
}

class _SoundBankEditorState extends State<SoundBankEditor> {
  late final _name = TextEditingController(text: widget.title);
  late final _sounds = Map.of(widget.initial.sounds);
  final _imported = <Drum, ImportedSound>{};
  final _created = <String>{};
  final _loading = <Drum>{}, _failed = <Drum>{};
  bool _saving = false;
  Drum? _playing, _openMenu;
  int _request = 0;
  final _menus = {
    for (final slot in Drum.values)
      slot: GlobalKey<PopupMenuButtonState<_Choice>>(),
  };

  @override
  void initState() {
    super.initState();
    for (final entry in _sounds.entries) {
      if (entry.value.file != null) _checkFile(entry.key, entry.value);
    }
  }

  Future<void> _checkFile(Drum slot, BankSound sound) async {
    try {
      if (await widget.controller.sounds.files.read(sound.file!) != null) {
        return;
      }
    } catch (error) {
      debugPrint('Checking imported sound: $error');
    }
    if (mounted && _sounds[slot] == sound) {
      setState(() => _failed.add(slot));
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _stopPreview();
    unawaited(widget.controller.sounds.discardDraft(_created));
    super.dispose();
  }

  void _stopPreview() {
    _request++;
    if (_playing != null) widget.controller.cancelPreview();
    _playing = null;
  }

  Future<void> _preview(Drum slot) async {
    final stop = _playing == slot;
    setState(_stopPreview);
    if (stop) return;
    final request = _request;
    final c = widget.controller;
    setState(() => _playing = slot);
    var ok = false;
    try {
      if (c.playing) await c.stop();
      if (!mounted || request != _request) return;
      ok = await c.previewSound(_sounds[slot]!);
    } catch (error) {
      debugPrint('Sound preview: $error');
    }
    if (!mounted || request != _request) return;
    setState(() => _playing = null);
    if (!ok) {
      final l = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            c.failure == MetroFailure.playback
                ? l.metroPlaybackError
                : l.metroSoundFailed,
          ),
        ),
      );
    }
  }

  Future<void> _pick(Drum slot) async {
    final library = widget.controller.sounds;
    try {
      final file = await library.files.pick();
      if (!mounted || file == null) return;
      setState(() {
        _loading.add(slot);
        _failed.remove(slot);
      });
      final result = await library.files.importFile(file.uri);
      if (!mounted) {
        await library.discardDraft({result.file});
        return;
      }
      setState(() {
        _created.add(result.file);
        _sounds[slot] = _sounds[slot]!.imported(file.name, result.file);
        _imported[slot] = result;
      });
    } catch (error) {
      if (mounted) setState(() => _failed.add(slot));
    } finally {
      if (mounted) setState(() => _loading.remove(slot));
    }
  }

  Future<void> _choose(Drum slot, _Choice action) async {
    setState(_stopPreview);
    final old = _sounds[slot]!;
    BankSound? next;
    switch (action) {
      case _Choice.file:
        await _pick(slot);
        return;
      case _Choice.builtIn:
        final record = await _chooseRecord(context, old.record ?? Drum.bass);
        if (record != null) next = old.builtIn(record);
      case _Choice.mute:
        next = old.mute();
      case _Choice.sine:
      case _Choice.adjust:
        next = await showMetroDialog<BankSound>(
          context: context,
          builder: (_) =>
              _SoundDialog(initial: old, sine: action == _Choice.sine),
        );
    }
    if (!mounted || next == null) return;
    setState(() {
      _sounds[slot] = next!;
      if (action != _Choice.adjust) {
        _failed.remove(slot);
        _imported.remove(slot);
      }
    });
  }

  Future<void> _save() async {
    if (_saving || _loading.isNotEmpty) return;
    setState(() {
      _stopPreview();
      _saving = true;
    });
    final library = widget.controller.sounds;
    final saved = library.save(_name.text, _sounds, editId: widget.editId);
    await library.flush();
    if (!mounted) return;
    setState(() => _saving = false);
    Navigator.pop(context, saved);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 64,
          titleSpacing: 0,
          leading: IconButton(
            key: const Key('sound-editor-back'),
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: _saving ? null : () => Navigator.pop(context),
            icon: const MetroIcon('arrow_back_24px'),
          ),
          title: Text(l.metroSoundEditor),
          actions: [
            TextButton(
              key: const Key('bank-save'),
              onPressed: _saving || _loading.isNotEmpty ? null : _save,
              child: _saving
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l.save),
            ),
          ],
        ),
        body: SafeArea(
          child: IgnorePointer(
            ignoring: _saving,
            child: ListView(
              children: [
                TextField(
                  key: const Key('bank-name'),
                  controller: _name,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    filled: true,
                    labelText: l.metroBankName,
                    suffixIcon: IconButton(
                      key: const Key('bank-clear'),
                      onPressed: _name.clear,
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).deleteButtonTooltip,
                      icon: const MetroIcon('close_24px'),
                    ),
                  ),
                ),
                for (final slot in Drum.values) _row(context, slot, l),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(BuildContext context, Drum slot, AppLocalizations l) {
    final sound = _sounds[slot]!;
    final key = 'sound-${slot.name}';
    final busy = _loading.contains(slot);
    final imported = _imported[slot];
    final duration = imported == null
        ? ''
        : tempoText(context, imported.seconds);
    final failed = _failed.contains(slot);
    final message = busy
        ? l.metroSoundLoading
        : failed
        ? l.metroSoundFailed
        : imported == null
        ? null
        : imported.shortened
        ? l.metroSoundShortened(duration)
        : l.metroSoundImported(duration);
    final label = switch (sound.source) {
      SoundSource.builtIn => sound.record!.label(l),
      SoundSource.mute => l.metroNoteRest,
      SoundSource.sine =>
        '${l.metroSine}, ${l.hertzStr(tempoText(context, sound.frequency!))}, ${l.metroSeconds(tempoText(context, sound.seconds!))}',
      SoundSource.file => sound.name!,
    };
    final playing = _playing == slot;
    final slotName = slot.label(l);
    // All seven quarter-note vectors have a 22 × 50 viewport.
    const noteWidth = 56 * 22 / 50;
    final colors = Theme.of(context).colorScheme;
    PopupMenuItem<_Choice> option(_Choice action, String icon, String title) =>
        PopupMenuItem(
          key: Key('sound-option-${action.name}'),
          value: action,
          child: Row(
            children: [
              MetroIcon(icon),
              const SizedBox(width: 12),
              Flexible(child: Text(title)),
            ],
          ),
        );
    return ListTile(
      key: Key(key),
      minTileHeight: 72,
      contentPadding: const EdgeInsetsDirectional.only(start: 16, end: 4),
      selected: playing || _openMenu == slot,
      selectedColor: colors.onSecondaryContainer,
      selectedTileColor: colors.secondaryContainer,
      leading: ExcludeSemantics(
        child: Stack(
          children: [
            const Positioned.fill(
              child: MetroIcon('ic_notelines', fit: BoxFit.fill),
            ),
            MetroIcon('ic_note2_${slot.glyph}', size: 56, width: noteWidth),
          ],
        ),
      ),
      title: Text(
        label,
        semanticsLabel: slotName == label ? label : '$slotName, $label',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: message == null
          ? null
          : Text(
              message,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: failed || imported?.shortened == true
                    ? colors.error
                    : null,
              ),
            ),
      onTap: busy ? null : () => _menus[slot]!.currentState!.showButtonMenu(),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (busy)
            const SizedBox.square(
              dimension: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            IconButton(
              key: Key('$key-preview'),
              tooltip:
                  '${playing ? l.metroStopPlayback : l.metroAudition} · $slotName',
              onPressed: () => _preview(slot),
              icon: MetroIcon(playing ? 'ic_stop' : 'play_arrow_24px'),
            ),
          PopupMenuButton<_Choice>(
            position: PopupMenuPosition.under,
            key: _menus[slot],
            tooltip: metroMenuTooltip(context, slotName),
            enabled: !busy,
            icon: const MetroIcon('more_vert_24px'),
            onOpened: () => setState(() => _openMenu = slot),
            onCanceled: () => setState(() => _openMenu = null),
            onSelected: (value) {
              setState(() => _openMenu = null);
              _choose(slot, value);
            },
            itemBuilder: (_) => [
              option(_Choice.file, 'folder_open_24px', l.metroOpenFile),
              option(_Choice.builtIn, 'music_note_24px', l.metroBuiltInSound),
              option(_Choice.sine, 'sine_24px', l.metroSine),
              option(_Choice.mute, 'rest24', l.metroNoteRest),
              const PopupMenuDivider(),
              option(
                _Choice.adjust,
                'ic_volume_up',
                PlatformCapabilities.supportsSoundVibration
                    ? '${l.metroVolume} · ${l.metroVibrationDuration}'
                    : l.metroVolume,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

Future<Drum?> _chooseRecord(BuildContext context, Drum current) {
  final l = AppLocalizations.of(context)!;
  return showMetroDialog<Drum>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: const MetroIcon('music_note_24px'),
      title: Text(l.metroChooseSound),
      scrollable: true,
      content: RadioGroup<Drum>(
        groupValue: current,
        onChanged: (value) => Navigator.pop(ctx, value),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final record in Drum.values.where((d) => d != Drum.rest))
              RadioListTile(
                value: record,
                key: Key('record-${record.name}'),
                title: Text(record.label(l)),
                contentPadding: EdgeInsets.zero,
              ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
      ],
    ),
  );
}

class _SoundDialog extends StatefulWidget {
  const _SoundDialog({required this.initial, required this.sine});
  final BankSound initial;
  final bool sine;
  @override
  State<_SoundDialog> createState() => _SoundDialogState();
}

class _SoundDialogState extends State<_SoundDialog> {
  late final TextEditingController _first, _duration;
  late double _volume = widget.initial.volume;
  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _first = TextEditingController(
      text: widget.sine
          ? (initial.frequency ?? 440).toString().replaceFirst(
              RegExp(r'\.0$'),
              '',
            )
          : initial.vibrationMs.toString(),
    );
    _duration = TextEditingController(text: (initial.seconds ?? .1).toString());
  }

  @override
  void dispose() {
    _first.dispose();
    _duration.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final sine = widget.sine;
    double? number(String s) => double.tryParse(s.trim().replaceAll(',', '.'));
    final hz = number(_first.text);
    final duration = number(_duration.text);
    final vibration = int.tryParse(_first.text.trim());
    final showVibration = PlatformCapabilities.supportsSoundVibration;
    final valid = sine
        ? BankSound.validFrequency(hz)
        : !showVibration ||
              (vibration != null && vibration >= 0 && vibration <= 2147483647);
    final canSave = valid && (!sine || BankSound.validDuration(duration));
    void submit() {
      if (!canSave) return;
      Navigator.pop(
        context,
        sine
            ? widget.initial.sine(hz!, duration!)
            : widget.initial.adjust(
                volume: _volume,
                vibrationMs: showVibration
                    ? vibration
                    : widget.initial.vibrationMs,
              ),
      );
    }

    Widget field(
      String key,
      TextEditingController text,
      String label,
      String units,
      String? error,
    ) => TextField(
      key: Key(key),
      controller: text,
      keyboardType: TextInputType.numberWithOptions(decimal: sine),
      textInputAction: TextInputAction.done,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        filled: true,
        prefixIcon: sine
            ? null
            : const Center(
                widthFactor: 1,
                heightFactor: 1,
                child: MetroIcon('ic_vibrating_note'),
              ),
        labelText: label,
        suffixText: units,
        errorText: error,
        errorMaxLines: 2,
        suffixIcon: IconButton(
          tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
          icon: const MetroIcon('clear_24px'),
          onPressed: () => setState(text.clear),
        ),
      ),
    );
    final compact =
        MediaQuery.sizeOf(context).height -
            MediaQuery.viewInsetsOf(context).bottom <
        300;
    return AlertDialog(
      icon: compact ? null : MetroIcon(sine ? 'sine_24px' : 'ic_volume_up'),
      title: Text(sine ? l.metroSine : l.metroVolume),
      insetPadding: compact ? const EdgeInsets.symmetric(horizontal: 16) : null,
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (sine) ...[
            field(
              'sound-hz',
              _first,
              l.frequency,
              'Hz',
              valid ? null : '${l.invalidValue} 20 – 20000 Hz',
            ),
            const SizedBox(height: 16),
            field(
              'sound-duration',
              _duration,
              l.metroDuration,
              's',
              BankSound.validDuration(duration)
                  ? null
                  : '${l.invalidValue} 0 < t ≤ 2 s',
            ),
          ] else ...[
            Text(l.metroVolumeAndPercent((_volume * 100).round())),
            MetroSlider(
              title: l.metroVolume,
              format: (v) => l.metroPercent((v * 100).round()),
              sliderKey: const Key('sound-volume'),
              value: _volume,
              divisions: 100,
              onChanged: (v) => setState(() => _volume = v),
            ),
            if (showVibration) ...[
              const SizedBox(height: 12),
              field(
                'sound-vibration',
                _first,
                l.metroVibrationDuration,
                'ms',
                valid ? null : l.invalidInteger,
              ),
            ],
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        TextButton(
          key: const Key('sound-confirm'),
          onPressed: canSave ? submit : null,
          child: Text(l.confirm),
        ),
      ],
    );
  }
}
