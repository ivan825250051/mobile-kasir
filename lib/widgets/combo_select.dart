import 'dart:math';
import 'package:flutter/material.dart';
import 'rp_icon.dart';
import 'rp_theme.dart';

class ComboOption<T> {
  final String value;
  final T data;
  final bool disabled;

  const ComboOption({
    required this.value,
    required this.data,
    this.disabled = false,
  });
}

class ComboSelect<T> extends StatefulWidget {
  final List<ComboOption<T>> options;
  final String value;
  final ValueChanged<String> onChange;
  final String placeholder;
  final String Function(T data) listFormatter;
  final String Function(T data)? buttonFormatter;
  final bool disabled;
  final String? fallbackLabel;

  const ComboSelect({
    super.key,
    required this.options,
    required this.value,
    required this.onChange,
    this.placeholder = '-- Pilih --',
    required this.listFormatter,
    this.buttonFormatter,
    this.disabled = false,
    this.fallbackLabel,
  });

  @override
  State<ComboSelect<T>> createState() => _ComboSelectState<T>();
}

class _ComboSelectState<T> extends State<ComboSelect<T>> {
  final OverlayPortalController _portalController = OverlayPortalController();
  final LayerLink _layerLink = LayerLink();
  final GlobalKey _buttonKey = GlobalKey();
  final ScrollController _scrollController = ScrollController();

  bool _isOpen = false;
  bool _openUpward = false;
  double _maxHeight = 280;
  double _buttonWidth = 260;

  static const double _rowHeight = 40;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _close() {
    if (!_isOpen) return;
    _portalController.hide();
    setState(() => _isOpen = false);
  }

  void _toggle() {
    if (widget.disabled) return;
    if (_isOpen) {
      _close();
      return;
    }

    final renderBox =
        _buttonKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox != null) {
      final offset = renderBox.localToGlobal(Offset.zero);
      final size = renderBox.size;
      final media = MediaQuery.of(context);
      final screenHeight = media.size.height - media.viewInsets.bottom;
      final spaceBelow = screenHeight - (offset.dy + size.height) - 12;
      final spaceAbove = offset.dy - media.padding.top - 12;
      final shouldOpenUp = spaceBelow < 160 && spaceAbove > spaceBelow;
      final usable = shouldOpenUp ? spaceAbove : spaceBelow;
      final rowsFit = (usable / _rowHeight).floor() * _rowHeight;
      final computedMax =
          max(120.0, min(7 * _rowHeight, rowsFit > 0 ? rowsFit : 120.0));

      _openUpward = shouldOpenUp;
      _maxHeight = computedMax;
      _buttonWidth = size.width;
    }

    setState(() => _isOpen = true);
    _portalController.show();

    final selectedIdx =
        widget.options.indexWhere((o) => o.value == widget.value);
    if (selectedIdx > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          final target = (selectedIdx * _rowHeight)
              .clamp(0.0, _scrollController.position.maxScrollExtent);
          _scrollController.jumpTo(target);
        }
      });
    }
  }

  String _resolveButtonLabel() {
    for (final opt in widget.options) {
      if (opt.value == widget.value) {
        final fmt = widget.buttonFormatter ?? widget.listFormatter;
        return fmt(opt.data);
      }
    }
    if (widget.value.isNotEmpty && widget.fallbackLabel != null) {
      return widget.fallbackLabel!;
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final c = RpColors.of(context);
    final buttonLabel = _resolveButtonLabel();
    final chevronColor =
        c.isDark ? const Color(0xFFE3D3C3) : const Color(0xFF755B4C);

    return OverlayPortal(
      controller: _portalController,
      overlayChildBuilder: (overlayContext) {
        final oc = RpColors.of(overlayContext);
        final activeBg =
            oc.isDark ? const Color(0xFF3E211D) : const Color(0xFFFFE6DF);
        final activeFg =
            oc.isDark ? const Color(0xFFFF9585) : const Color(0xFFB52616);

        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: _close,
              ),
            ),
            CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              targetAnchor:
                  _openUpward ? Alignment.topLeft : Alignment.bottomLeft,
              followerAnchor:
                  _openUpward ? Alignment.bottomLeft : Alignment.topLeft,
              offset: Offset(0, _openUpward ? -4 : 4),
              child: Material(
                color: Colors.transparent,
                child: Container(
                  width: _buttonWidth,
                  constraints: BoxConstraints(maxHeight: _maxHeight),
                  decoration: BoxDecoration(
                    color: oc.isDark
                        ? const Color(0xFF2D231E)
                        : const Color(0xFFFFFFFF),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: oc.inputBorder, width: 1),
                    boxShadow: const [
                      BoxShadow(
                        color: Color.fromRGBO(0, 0, 0, 0.18),
                        blurRadius: 16,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: widget.options.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            child: Text(
                              'Tidak ada pilihan',
                              style: TextStyle(
                                fontSize: 13,
                                color: oc.placeholder,
                              ),
                            ),
                          )
                        : ListView.builder(
                            controller: _scrollController,
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            shrinkWrap: true,
                            itemCount: widget.options.length,
                            itemBuilder: (_, idx) {
                              final opt = widget.options[idx];
                              final isSelected = opt.value == widget.value;
                              return InkWell(
                                onTap: opt.disabled
                                    ? null
                                    : () {
                                        widget.onChange(opt.value);
                                        _close();
                                      },
                                child: Container(
                                  constraints: const BoxConstraints(
                                    minHeight: _rowHeight,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  color: isSelected
                                      ? activeBg
                                      : Colors.transparent,
                                  alignment: Alignment.centerLeft,
                                  child: Opacity(
                                    opacity: opt.disabled ? 0.5 : 1,
                                    child: Text(
                                      widget.listFormatter(opt.data),
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: isSelected
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                        color: isSelected ? activeFg : oc.ink,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
      child: CompositedTransformTarget(
        link: _layerLink,
        child: Opacity(
          opacity: widget.disabled ? 0.6 : 1,
          child: InkWell(
            key: _buttonKey,
            onTap: _toggle,
            borderRadius: BorderRadius.circular(7),
            child: Container(
              constraints: const BoxConstraints(minHeight: 38),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: _isOpen ? c.inputFocusBg : c.inputBg,
                borderRadius: BorderRadius.circular(7),
                border: Border.all(
                  color: _isOpen ? c.inputFocusBorder : c.inputBorder,
                  width: _isOpen ? 1.5 : 1,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      buttonLabel.isNotEmpty ? buttonLabel : widget.placeholder,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        color: buttonLabel.isNotEmpty ? c.ink : c.placeholder,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedRotation(
                    turns: _isOpen ? 0.5 : 0,
                    duration: const Duration(milliseconds: 150),
                    child: RpIcon(
                      'CHEVRON_DOWN',
                      size: 16,
                      color: chevronColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
