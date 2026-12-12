import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/format.dart';
import 'rp_theme.dart';

class _MemberIdFormatter extends TextInputFormatter {
  static final RegExp _pattern = RegExp(r'^MBR-\d{0,4}$');
  static const int _minCaret = 4;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final upper = newValue.text.toUpperCase();
    if (_pattern.hasMatch(upper)) {
      final base = newValue.selection.baseOffset.clamp(_minCaret, upper.length);
      final extent =
          newValue.selection.extentOffset.clamp(_minCaret, upper.length);
      return TextEditingValue(
        text: upper,
        selection: TextSelection(baseOffset: base, extentOffset: extent),
      );
    }

    final fallbackText = _pattern.hasMatch(oldValue.text.toUpperCase())
        ? oldValue.text.toUpperCase()
        : kMemberPrefix;
    final safePos =
        oldValue.selection.end.clamp(_minCaret, fallbackText.length);
    return TextEditingValue(
      text: fallbackText,
      selection: TextSelection.collapsed(offset: safePos),
    );
  }
}

class MemberIdInput extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final bool enabled;
  final String placeholder;
  final VoidCallback? onSubmitted;

  const MemberIdInput({
    super.key,
    required this.controller,
    this.focusNode,
    this.enabled = true,
    this.placeholder = 'MBR-0001',
    this.onSubmitted,
  });

  @override
  State<MemberIdInput> createState() => _MemberIdInputState();
}

class _MemberIdInputState extends State<MemberIdInput> {
  static const int _minCaret = 4;
  late FocusNode _focusNode;
  bool _ownsFocusNode = false;

  @override
  void initState() {
    super.initState();
    if (widget.focusNode != null) {
      _focusNode = widget.focusNode!;
    } else {
      _focusNode = FocusNode();
      _ownsFocusNode = true;
    }
    _focusNode.addListener(_onFocusChange);
    widget.controller.addListener(_clampCaret);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    widget.controller.removeListener(_clampCaret);
    if (_ownsFocusNode) {
      _focusNode.dispose();
    }
    super.dispose();
  }

  void _onFocusChange() {
    if (_focusNode.hasFocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _clampCaret());
    }
  }

  void _clampCaret() {
    final text = widget.controller.text;
    if (text.length < _minCaret) return;
    final sel = widget.controller.selection;
    if (!sel.isValid) return;
    if (sel.baseOffset < _minCaret || sel.extentOffset < _minCaret) {
      final newBase = sel.baseOffset.clamp(_minCaret, text.length);
      final newExtent = sel.extentOffset.clamp(_minCaret, text.length);
      widget.controller.selection = TextSelection(
        baseOffset: newBase,
        extentOffset: newExtent,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = RpColors.of(context);
    return TextField(
      controller: widget.controller,
      focusNode: _focusNode,
      enabled: widget.enabled,
      keyboardType: TextInputType.number,
      textCapitalization: TextCapitalization.characters,
      autocorrect: false,
      enableSuggestions: false,
      inputFormatters: [_MemberIdFormatter()],
      onTap: () =>
          WidgetsBinding.instance.addPostFrameCallback((_) => _clampCaret()),
      onSubmitted: (_) => widget.onSubmitted?.call(),
      style: TextStyle(fontSize: 15, color: c.ink),
      decoration: c.inputDecoration(hintText: widget.placeholder),
    );
  }
}
