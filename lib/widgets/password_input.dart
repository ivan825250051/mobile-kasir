import 'package:flutter/material.dart';
import 'rp_icon.dart';
import 'rp_theme.dart';

class PasswordInput extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String placeholder;
  final int resetSignal;
  final VoidCallback? onSubmitted;

  const PasswordInput({
    super.key,
    required this.controller,
    this.focusNode,
    this.placeholder = 'Masukkan password',
    this.resetSignal = 0,
    this.onSubmitted,
  });

  @override
  State<PasswordInput> createState() => _PasswordInputState();
}

class _PasswordInputState extends State<PasswordInput> {
  bool _visible = false;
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
  }

  @override
  void didUpdateWidget(covariant PasswordInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.resetSignal != widget.resetSignal && _visible) {
      setState(() => _visible = false);
    }
  }

  @override
  void dispose() {
    if (_ownsFocusNode) {
      _focusNode.dispose();
    }
    super.dispose();
  }

  void _toggleVisibility() {
    setState(() => _visible = !_visible);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _focusNode.requestFocus();
      final len = widget.controller.text.length;
      widget.controller.selection = TextSelection.collapsed(offset: len);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = RpColors.of(context);
    final eyeColor =
        c.isDark ? const Color(0xFFE3D3C3) : const Color(0xFF755B4C);

    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: widget.controller,
            focusNode: _focusNode,
            obscureText: !_visible,
            autocorrect: false,
            enableSuggestions: false,
            onSubmitted: (_) => widget.onSubmitted?.call(),
            style: TextStyle(fontSize: 15, color: c.ink),
            decoration: c.inputDecoration(hintText: widget.placeholder),
          ),
        ),
        const SizedBox(width: 6),
        Tooltip(
          message: _visible ? 'Sembunyikan password' : 'Lihat password',
          child: Material(
            color: c.inputBg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(7),
              side: BorderSide(color: c.inputBorder, width: 1),
            ),
            child: InkWell(
              onTap: _toggleVisibility,
              borderRadius: BorderRadius.circular(7),
              child: SizedBox(
                width: 38,
                height: 38,
                child: Center(
                  child: RpIcon(
                    _visible ? 'EYE_OPEN' : 'EYE_SLASH',
                    size: 18,
                    color: eyeColor,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
