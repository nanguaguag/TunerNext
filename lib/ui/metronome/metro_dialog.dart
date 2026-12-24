import 'package:flutter/material.dart';

/// Match the reference phone dialogs while leaving room on narrow displays.
/// Keep this theme local to the metronome routes.
Future<T?> showMetroDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) => showDialog<T>(
  context: context,
  builder: (_) => _MetroDialog(builder: builder),
);

class _MetroDialog extends StatefulWidget {
  const _MetroDialog({required this.builder});
  final WidgetBuilder builder;

  @override
  State<_MetroDialog> createState() => _MetroDialogState();
}

class _MetroDialogState extends State<_MetroDialog> {
  Orientation? _orientation;
  bool _keyboardVisible = false;
  FocusNode? _rotatingField;
  Duration _deadline = Duration.zero;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final orientation = MediaQuery.orientationOf(context);
    final visible = MediaQuery.viewInsetsOf(context).bottom > 0;
    final binding = WidgetsBinding.instance;
    final now = binding.currentFrameTimeStamp;
    final focus = FocusManager.instance.primaryFocus;

    // Android can dismiss the IME several frames after rotating while keeping
    // the same input client. Only restore a previously visible keyboard once,
    // within that transition, and never move focus to another field.
    if (_orientation != orientation) {
      _rotatingField = _keyboardVisible ? focus : null;
      _deadline = now + const Duration(seconds: 1);
    }
    _orientation = orientation;
    _keyboardVisible = visible;
    if (now > _deadline ||
        focus != _rotatingField ||
        ModalRoute.isCurrentOf(context) != true) {
      _rotatingField = null;
    }
    if (!visible && _rotatingField != null) {
      final field = _rotatingField!;
      _rotatingField = null;
      binding.addPostFrameCallback((_) {
        if (!mounted ||
            !field.hasPrimaryFocus ||
            _keyboardVisible ||
            ModalRoute.of(context)?.isCurrent != true ||
            binding.lifecycleState != AppLifecycleState.resumed) {
          return;
        }
        field.context
            ?.findAncestorStateOfType<EditableTextState>()
            ?.requestKeyboard();
      });
    }
  }

  @override
  Widget build(BuildContext context) => DialogTheme(
    data: DialogTheme.of(context).copyWith(
      constraints: BoxConstraints(
        minWidth: 320,
        maxWidth: MediaQuery.sizeOf(context).shortestSide < 600 ? 320 : 560,
      ),
      // showDialog already excludes the system bars. A second vertical
      // inset hides the third choice on landscape phones.
      insetPadding: MediaQuery.sizeOf(context).height < 600
          ? const EdgeInsets.symmetric(horizontal: 24)
          : const EdgeInsets.all(24),
    ),
    child: Builder(builder: widget.builder),
  );
}
