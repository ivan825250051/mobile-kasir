import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../utils/format.dart';

class RpIcon extends StatelessWidget {
  final String name;
  final double size;
  final Color? color;

  const RpIcon(
    this.name, {
    super.key,
    this.size = 16,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final path = kSvgPaths[name] ?? '';
    final resolvedColor =
        color ?? IconTheme.of(context).color ?? const Color(0xFF2C1810);
    final svg = '<svg viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">'
        '<path d="$path" fill="currentColor"/></svg>';

    return SvgPicture.string(
      svg,
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(resolvedColor, BlendMode.srcIn),
    );
  }
}

enum StatusKind { success, error, info }

class StatusState {
  final StatusKind kind;
  final String text;

  const StatusState({
    required this.kind,
    required this.text,
  });
}

class StatusMessage extends StatelessWidget {
  final StatusState? status;
  final TextAlign textAlign;
  final bool center;
  final double fontSize;

  const StatusMessage({
    super.key,
    required this.status,
    this.textAlign = TextAlign.start,
    this.center = false,
    this.fontSize = 12.5,
  });

  @override
  Widget build(BuildContext context) {
    final st = status;
    if (st == null || st.text.isEmpty) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final Color color;
    switch (st.kind) {
      case StatusKind.success:
        color = isDark ? const Color(0xFF7FE075) : const Color(0xFF38802E);
        break;
      case StatusKind.error:
        color = isDark ? const Color(0xFFFF8A7A) : const Color(0xFFC92A18);
        break;
      case StatusKind.info:
        color = isDark ? const Color(0xFFBFA999) : const Color(0xFF755B4C);
        break;
    }

    return Row(
      mainAxisSize: center ? MainAxisSize.min : MainAxisSize.max,
      mainAxisAlignment:
          center ? MainAxisAlignment.center : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (st.kind == StatusKind.success)
          Padding(
            padding: const EdgeInsets.only(top: 1, right: 6),
            child: RpIcon('CHECK_CIRCLE', size: 16, color: color),
          )
        else if (st.kind == StatusKind.error)
          Padding(
            padding: const EdgeInsets.only(top: 1, right: 6),
            child: RpIcon('ERROR', size: 16, color: color),
          ),
        Flexible(
          child: Text(
            st.text,
            textAlign: textAlign,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}
