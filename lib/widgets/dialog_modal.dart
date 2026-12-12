import 'dart:async';
import 'package:flutter/material.dart';
import '../utils/beep.dart';
import 'rp_icon.dart';
import 'rp_theme.dart';

class DialogConfig {
  final String title;
  final String? badgeText;
  final String? messageText;
  final VoidCallback? onConfirm;

  const DialogConfig({
    required this.title,
    this.badgeText,
    this.messageText,
    this.onConfirm,
  });
}

class DialogModal extends StatefulWidget {
  final DialogConfig? dialog;
  final VoidCallback onClose;

  const DialogModal({
    super.key,
    required this.dialog,
    required this.onClose,
  });

  @override
  State<DialogModal> createState() => _DialogModalState();
}

class _DialogModalState extends State<DialogModal> {
  bool _visible = false;
  bool _pulse = false;
  Timer? _pulseTimer;

  @override
  void initState() {
    super.initState();
    if (widget.dialog != null) {
      _onOpen();
    }
  }

  @override
  void didUpdateWidget(covariant DialogModal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.dialog != null && widget.dialog != oldWidget.dialog) {
      _onOpen();
    } else if (widget.dialog == null) {
      _visible = false;
    }
  }

  void _onOpen() {
    _visible = false;
    _pulse = false;
    BeepUtil.playBeep();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.dialog != null) {
        setState(() => _visible = true);
      }
    });
  }

  void _triggerBackdropFeedback() {
    BeepUtil.playBeep();
    _pulseTimer?.cancel();
    setState(() => _pulse = true);
    _pulseTimer = Timer(const Duration(milliseconds: 150), () {
      if (mounted) {
        setState(() => _pulse = false);
      }
    });
  }

  @override
  void dispose() {
    _pulseTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dlg = widget.dialog;
    if (dlg == null) return const SizedBox.shrink();

    final c = RpColors.of(context);
    final iconCircleBg =
        c.isDark ? const Color(0xFF3D2E15) : const Color(0xFFFFF4D6);
    final iconCircleBorder =
        c.isDark ? const Color(0xFF7D5E22) : const Color(0xFFF7C644);
    final badgeBg =
        c.isDark ? const Color(0xFF362814) : const Color(0xFFFFF8E6);
    final badgeBorder =
        c.isDark ? const Color(0xFF6B5022) : const Color(0xFFF4D27A);
    final badgeTextColor =
        c.isDark ? const Color(0xFFF7C644) : const Color(0xFF8C4E08);

    return Positioned.fill(
      child: AnimatedOpacity(
        opacity: _visible ? 1 : 0,
        duration: const Duration(milliseconds: 130),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _triggerBackdropFeedback,
          child: Container(
            color: c.backdrop,
            padding: const EdgeInsets.all(16),
            alignment: Alignment.center,
            child: GestureDetector(
              onTap: () {},
              child: AnimatedScale(
                scale: _pulse ? 1.018 : 1.0,
                duration: const Duration(milliseconds: 75),
                curve: _pulse ? Curves.easeOut : Curves.easeIn,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: 410,
                    maxHeight: MediaQuery.sizeOf(context).height * 0.9,
                  ),
                  child: Material(
                    color: c.dialog,
                    elevation: 18,
                    shadowColor: Colors.black45,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: c.dialogBorder, width: 1.5),
                    ),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: iconCircleBg,
                              border: Border.all(
                                color: iconCircleBorder,
                                width: 1.5,
                              ),
                            ),
                            child: const Center(
                              child: RpIcon(
                                'WARNING',
                                size: 28,
                                color: Color(0xFFD97724),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            dlg.title,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.bold,
                              color: c.ink,
                            ),
                          ),
                          if (dlg.badgeText != null &&
                              dlg.badgeText!.trim().isNotEmpty) ...[
                            const SizedBox(height: 14),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: badgeBg,
                                borderRadius: BorderRadius.circular(10),
                                border:
                                    Border.all(color: badgeBorder, width: 1),
                              ),
                              child: Text(
                                dlg.badgeText!,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: badgeTextColor,
                                ),
                              ),
                            ),
                          ],
                          if (dlg.messageText != null &&
                              dlg.messageText!.trim().isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Text(
                              dlg.messageText!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                color: c.inkSecondary,
                              ),
                            ),
                          ],
                          const SizedBox(height: 20),
                          SizedBox(
                            height: 42,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minWidth: 140),
                              child: ElevatedButton(
                                onPressed: () {
                                  dlg.onConfirm?.call();
                                  widget.onClose();
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: c.red,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: const Text(
                                  'Mengerti',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
