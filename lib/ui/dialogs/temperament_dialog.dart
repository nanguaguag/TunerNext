import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../core/share/share_helper.dart';
import '../../domain/models/musical_note.dart';
import '../../domain/models/note_print_options.dart';
import '../../domain/scala/scala_parser.dart';
import '../../domain/scala/scala_serializer.dart';
import '../../domain/temperaments/custom_temperament.dart';
import '../../domain/temperaments/predefined_temperament.dart';
import '../../domain/temperaments/temperament.dart';
import '../../l10n/app_localizations.dart';
import '../screens/temperament_editor_screen.dart';
import 'root_note_dialog.dart';
import 'temperament_info_dialog.dart';

/// Interactive modal dialog for selecting from predefined (EDO 5-72 and 18 historical)
/// and custom temperaments, with Root Note selection, editor launch, and `.scl` import/export.
///
/// 1:1 parity with Kotlin `de.moekadu.tuner.ui.temperaments.TemperamentDialog2`.
class TemperamentDialog extends StatefulWidget {
  const TemperamentDialog({
    super.key,
    required this.selectedTemperament,
    this.customTemperaments = const [],
    this.rootNote,
    this.notePrintOptions = const NotePrintOptions(),
    this.preferFlat = false,
    required this.onSelectTemperament,
    this.onRootNoteChanged,
    this.onAddCustomTemperament,
    this.onUpdateCustomTemperament,
    this.onDeleteCustomTemperament,
    this.asPage = false,
  });

  /// Currently active musical temperament.
  final Temperament selectedTemperament;

  /// Optional list of user-created or imported custom temperaments.
  final List<Temperament> customTemperaments;

  /// Active temperament root note (defaults to `selectedTemperament.rootNote`).
  final MusicalNote? rootNote;

  /// Formatting options for displaying root/scale note names.
  final NotePrintOptions notePrintOptions;

  /// Sharp/flat preference for note formatting.
  final bool preferFlat;

  /// Callback when a temperament is selected.
  final ValueChanged<Temperament> onSelectTemperament;

  /// Callback when the tonal root note is changed.
  final ValueChanged<MusicalNote>? onRootNoteChanged;

  /// Callback when a new custom temperament is created or imported.
  final ValueChanged<CustomTemperament>? onAddCustomTemperament;

  /// Callback when an existing custom temperament is edited.
  final ValueChanged<CustomTemperament>? onUpdateCustomTemperament;

  /// Callback when a custom temperament is deleted.
  final ValueChanged<Temperament>? onDeleteCustomTemperament;

  /// Whether to render as a full-screen page instead of a modal dialog.
  final bool asPage;

  @override
  State<TemperamentDialog> createState() => _TemperamentDialogState();
}

class _TemperamentDialogState extends State<TemperamentDialog> {
  late Temperament _edo12;
  late List<Temperament> _edoTemperaments;
  late List<Temperament> _historicalTemperaments;
  late List<Temperament> _customTemperaments;
  late MusicalNote _currentRoot;
  String _searchQuery = '';
  bool _edoExpanded = false;
  bool _historicalExpanded = true;
  bool _customExpanded = true;

  @override
  void initState() {
    super.initState();
    _currentRoot = widget.rootNote ?? widget.selectedTemperament.rootNote;
    _rebuildPredefinedLists();
    _customTemperaments = List<Temperament>.from(widget.customTemperaments);
  }

  @override
  void didUpdateWidget(TemperamentDialog oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextRoot = widget.rootNote ?? widget.selectedTemperament.rootNote;
    if (nextRoot != _currentRoot) {
      _currentRoot = nextRoot;
      _rebuildPredefinedLists();
    }
    if (widget.customTemperaments != oldWidget.customTemperaments) {
      _customTemperaments = List<Temperament>.from(widget.customTemperaments);
    }
  }

  void _rebuildPredefinedLists() {
    _edo12 = PredefinedTemperaments.edo12(rootNote: _currentRoot);
    _edoTemperaments = PredefinedTemperaments.getEdoTemperaments(
      rootNote: _currentRoot,
    ).where((t) => t.equalOctaveDivision != 12).toList();
    _historicalTemperaments = PredefinedTemperaments.getHistoricalTemperaments(
      rootNote: _currentRoot,
    );
  }

  bool _matches(Temperament t, String query) {
    if (query.isEmpty) return true;
    return t.name.toLowerCase().contains(query) ||
        t.abbreviation.toLowerCase().contains(query) ||
        t.description.toLowerCase().contains(query);
  }

  List<Temperament> _filter(List<Temperament> list, String query) {
    if (query.isEmpty) return list;
    return list.where((t) => _matches(t, query)).toList();
  }

  void _openRootNoteDialog() {
    showDialog<void>(
      context: context,
      builder: (_) => RootNoteDialog(
        initialRootNote: _currentRoot,
        temperament: widget.selectedTemperament,
        notePrintOptions: widget.notePrintOptions,
        preferFlat: widget.preferFlat,
        onDone: (newRoot) {
          setState(() {
            _currentRoot = newRoot;
            _rebuildPredefinedLists();
          });
          widget.onRootNoteChanged?.call(newRoot);
          if (widget.onRootNoteChanged == null) {
            widget.onSelectTemperament(
              widget.selectedTemperament.withRootNote(newRoot),
            );
          }
        },
      ),
    );
  }

  void _openEditor({Temperament? existing}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TemperamentEditorScreen(
          initialTemperament: existing,
          onSave: (custom) {
            setState(() {
              if (existing != null) {
                final idx = _customTemperaments.indexWhere(
                  (t) =>
                      t.stableId == existing.stableId &&
                      t.name == existing.name,
                );
                if (idx >= 0) {
                  _customTemperaments[idx] = custom;
                } else {
                  _customTemperaments.add(custom);
                }
              } else {
                _customTemperaments.add(custom);
              }
            });
            if (existing != null) {
              widget.onUpdateCustomTemperament?.call(custom);
            } else {
              widget.onAddCustomTemperament?.call(custom);
            }
          },
        ),
      ),
    );
  }

  Future<void> _importScl() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['scl', 'txt'],
      );
      if (files.isEmpty || files.first.path == null) return;
      final content = await File(files.first.path!).readAsString();
      if (content.trim().isEmpty) return;

      final parsed = const ScalaParser().parseScl(content);
      if (!parsed.isOk || parsed.scales.isEmpty) {
        if (!mounted) return;
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              parsed.errors.isNotEmpty
                  ? parsed.errors.first
                  : (l10n?.invalidSclFile ?? 'Invalid Scala (.scl) file.'),
            ),
          ),
        );
        return;
      }

      final baseId = DateTime.now().millisecondsSinceEpoch;
      final imported = <CustomTemperament>[];
      for (var i = 0; i < parsed.scales.length; i++) {
        imported.add(
          CustomTemperament.fromScalaScale(
            parsed.scales[i],
            stableId: -(baseId + i + 1),
          ),
        );
      }

      setState(() {
        _customTemperaments.addAll(imported);
      });
      for (final item in imported) {
        widget.onAddCustomTemperament?.call(item);
      }
    } catch (e) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n?.failedToImportScl('$e') ?? 'Failed to import .scl: $e',
          ),
        ),
      );
    }
  }

  Future<void> _exportScl(CustomTemperament item) async {
    final l10n = AppLocalizations.of(context);
    try {
      final sclText = const ScalaSerializer().serializeScl(item.toScalaScale());
      final bytes = Uint8List.fromList(utf8.encode(sclText));
      final safeName = item.name.replaceAll(RegExp(r'[^\w\-]+'), '_');
      await FilePicker.saveFile(
        fileName: '${safeName.isEmpty ? 'temperament' : safeName}.scl',
        bytes: bytes,
        mimeType: 'text/plain',
        dialogTitle: l10n?.exportSclTitle ?? 'Export Scala (.scl)',
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n?.failedToExportScl('$e') ?? 'Failed to export .scl: $e',
          ),
        ),
      );
    }
  }

  Future<void> _shareScl(CustomTemperament item) async {
    final l10n = AppLocalizations.of(context);
    final sclText = const ScalaSerializer().serializeScl(item.toScalaScale());
    final safeName = item.name.replaceAll(RegExp(r'[^\w\-]+'), '_');
    final fileName = '${safeName.isEmpty ? 'temperament' : safeName}.scl';
    final result = await ShareHelper.shareText(
      content: sclText,
      fileName: fileName,
      mimeType: 'text/plain',
      subject: item.name,
    );
    if (!mounted) return;
    if (result.status == ShareStatus.savedFallback) {
      final file =
          result.savedUri?.pathSegments.lastOrNull?.split('/').last ??
          result.fileName ??
          fileName;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n?.databaseNumSaved(1, file) ?? 'Saved 1 item to $file',
          ),
        ),
      );
      return;
    }
    if (result.status != ShareStatus.failed) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          l10n?.failedToShare(result.errorMessage ?? '') ??
              'Failed to share: ${result.errorMessage ?? ''}',
        ),
      ),
    );
  }

  void _confirmDeleteCustom(Temperament item) {
    final l10n = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n?.deleteLabel ?? 'Delete'),
        content: Text(
          l10n?.deleteCustomTemperamentConfirm(item.name) ??
              'Delete custom temperament "${item.name}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n?.cancel ?? 'Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              setState(() {
                _customTemperaments.removeWhere(
                  (t) => t.stableId == item.stableId && t.name == item.name,
                );
              });
              widget.onDeleteCustomTemperament?.call(item);
            },
            child: Text(l10n?.delete ?? 'Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final q = _searchQuery.trim().toLowerCase();

    final filteredEdo = _filter(_edoTemperaments, q);
    final filteredHistorical = _filter(_historicalTemperaments, q);
    final filteredCustom = _filter(_customTemperaments, q);

    final isSearching = q.isNotEmpty;
    final rootLabel = widget.notePrintOptions.formatNote(
      _currentRoot,
      withOctave: false,
      preferFlat: widget.preferFlat,
    );

    final searchAndRootBar = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          ActionChip(
            avatar: const Icon(Icons.key, size: 16),
            label: Text(
              '${l10n?.rootNote ?? 'Root'}: $rootLabel',
              style: const TextStyle(fontSize: 12),
            ),
            onPressed: _openRootNoteDialog,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText:
                    l10n?.searchTemperamentsHint ?? 'Search temperaments...',
                prefixIcon: const Icon(Icons.search, size: 20),
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (val) {
                setState(() {
                  _searchQuery = val;
                });
              },
            ),
          ),
        ],
      ),
    );

    final listContent = Expanded(
      child: ListView(
        children: [
          if (_matches(_edo12, q)) ...[
            _buildItem(context, _edo12, isCustom: false),
            const Divider(height: 1),
          ],
          if (_customTemperaments.isNotEmpty)
            _buildSection(
              context,
              title: l10n?.customTemperaments ?? 'Custom Temperaments',
              items: filteredCustom,
              isCustom: true,
              isExpanded: _customExpanded,
              isSearching: isSearching,
              onToggle: () =>
                  setState(() => _customExpanded = !_customExpanded),
            ),
          _buildSection(
            context,
            title: l10n?.edoTemperaments ?? 'Equal Temperaments (5 - 72 EDO)',
            items: filteredEdo,
            isCustom: false,
            isExpanded: _edoExpanded,
            isSearching: isSearching,
            onToggle: () => setState(() => _edoExpanded = !_edoExpanded),
          ),
          _buildSection(
            context,
            title: l10n?.otherTemperaments ?? 'Historical Temperaments',
            items: filteredHistorical,
            isCustom: false,
            isExpanded: _historicalExpanded,
            isSearching: isSearching,
            onToggle: () =>
                setState(() => _historicalExpanded = !_historicalExpanded),
          ),
        ],
      ),
    );

    if (widget.asPage) {
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n?.temperaments ?? 'Temperaments'),
          actions: [
            IconButton(
              icon: const Icon(Icons.file_open_outlined, size: 20),
              tooltip: l10n?.importScl ?? 'Import .scl',
              onPressed: _importScl,
            ),
            IconButton(
              icon: const Icon(Icons.add),
              tooltip: l10n?.newCustomTemperament ?? 'New custom temperament',
              onPressed: () => _openEditor(),
            ),
          ],
        ),
        body: Column(
          children: [
            const SizedBox(height: 4),
            searchAndRootBar,
            const Divider(height: 16),
            listContent,
          ],
        ),
      );
    }

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 550, maxHeight: 650),
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 8, 6),
              child: Row(
                children: [
                  const Icon(Icons.music_note),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n?.temperaments ?? 'Temperaments',
                      style: theme.textTheme.titleLarge,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.file_open_outlined, size: 20),
                    tooltip: l10n?.importScl ?? 'Import .scl',
                    onPressed: _importScl,
                  ),
                  IconButton(
                    icon: const Icon(Icons.add),
                    tooltip:
                        l10n?.newCustomTemperament ?? 'New custom temperament',
                    onPressed: () => _openEditor(),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () =>
                        Navigator.of(context, rootNavigator: true).pop(),
                  ),
                ],
              ),
            ),
            searchAndRootBar,
            const Divider(height: 16),
            listContent,
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required List<Temperament> items,
    required bool isCustom,
    required bool isExpanded,
    required bool isSearching,
    required VoidCallback onToggle,
  }) {
    if (items.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: isSearching ? null : onToggle,
          child: Container(
            color: theme.colorScheme.surfaceContainerHighest.withAlpha(80),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '$title (${items.length})',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (!isSearching)
                  Icon(
                    isExpanded ? Icons.expand_less : Icons.expand_more,
                    size: 20,
                    color: theme.colorScheme.primary,
                  ),
              ],
            ),
          ),
        ),
        if (isExpanded || isSearching)
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) =>
                _buildItem(context, items[index], isCustom: isCustom),
          ),
      ],
    );
  }

  Widget _buildItem(
    BuildContext context,
    Temperament item, {
    required bool isCustom,
  }) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final selected = widget.selectedTemperament;
    final isSelected =
        item.stableId == selected.stableId && item.name == selected.name;

    return ListTile(
      leading: isSelected
          ? Icon(Icons.check_circle, color: theme.colorScheme.primary)
          : const Icon(Icons.radio_button_unchecked),
      title: Text(
        item.name,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      subtitle: Text(
        item.abbreviation.isNotEmpty
            ? '${item.abbreviation} • ${item.description}'
            : item.description,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isCustom) ...[
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 18),
              tooltip: l10n?.editLabel ?? 'Edit',
              onPressed: () => _openEditor(existing: item),
            ),
            if (item is CustomTemperament) ...[
              IconButton(
                icon: const Icon(Icons.save_alt, size: 18),
                tooltip: l10n?.exportScl ?? 'Export .scl',
                onPressed: () => _exportScl(item),
              ),
              IconButton(
                icon: const Icon(Icons.share_outlined, size: 18),
                tooltip: l10n?.shareFile ?? 'Share',
                onPressed: () => _shareScl(item),
              ),
            ],
            IconButton(
              icon: const Icon(Icons.delete_outline, size: 18),
              tooltip: l10n?.deleteLabel ?? 'Delete',
              onPressed: () => _confirmDeleteCustom(item),
            ),
          ],
          IconButton(
            icon: const Icon(Icons.info_outline, size: 20),
            onPressed: () {
              showDialog<void>(
                context: context,
                builder: (_) => TemperamentInfoDialog(
                  temperament: item,
                  notePrintOptions: widget.notePrintOptions,
                  preferFlat: widget.preferFlat,
                ),
              );
            },
          ),
        ],
      ),
      onTap: () {
        widget.onSelectTemperament(item);
        Navigator.of(context, rootNavigator: !widget.asPage).pop();
      },
    );
  }
}
