import 'package:flutter/material.dart';

import '../l10n/l10n_extension.dart';

/// A [TextField] that shows a clear button whenever it contains text.
class ClearableTextField extends StatefulWidget {
  const ClearableTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.decoration = const InputDecoration(),
    this.autofocus = false,
    this.maxLines = 1,
    this.style,
    this.onChanged,
    this.onSubmitted,
    this.onTapOutside,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final InputDecoration decoration;
  final bool autofocus;
  final int? maxLines;
  final TextStyle? style;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TapRegionCallback? onTapOutside;

  @override
  State<ClearableTextField> createState() => _ClearableTextFieldState();
}

class _ClearableTextFieldState extends State<ClearableTextField> {
  late TextEditingController _controller;
  late bool _ownsController;

  @override
  void initState() {
    super.initState();
    _setController(widget.controller);
  }

  @override
  void didUpdateWidget(ClearableTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _controller.removeListener(_handleControllerChanged);
      if (_ownsController) _controller.dispose();
      _setController(widget.controller);
    }
  }

  void _setController(TextEditingController? controller) {
    _ownsController = controller == null;
    _controller = controller ?? TextEditingController();
    _controller.addListener(_handleControllerChanged);
  }

  void _handleControllerChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_handleControllerChanged);
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  Widget? _buildSuffixIcon(BuildContext context) {
    final clearButton = _controller.text.isEmpty
        ? null
        : IconButton(
            tooltip: context.l10n.clearInput,
            icon: const Icon(Icons.close),
            onPressed: () {
              _controller.clear();
              widget.onChanged?.call('');
            },
          );
    final existingSuffix = widget.decoration.suffixIcon;

    if (clearButton == null) return existingSuffix;
    if (existingSuffix == null) return clearButton;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [existingSuffix, clearButton],
    );
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      focusNode: widget.focusNode,
      decoration: widget.decoration.copyWith(
        suffixIcon: _buildSuffixIcon(context),
      ),
      autofocus: widget.autofocus,
      maxLines: widget.maxLines,
      style: widget.style,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      onTapOutside: widget.onTapOutside,
    );
  }
}
