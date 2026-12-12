import 'package:flutter/material.dart';
import '../controllers/theme_controller.dart';
import 'rp_icon.dart';

class ThemeToggleButton extends StatelessWidget {
  final ThemeController themeController;
  final bool compact;

  const ThemeToggleButton({
    super.key,
    required this.themeController,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = themeController.darkMode;
    final bg = isDark ? const Color(0xFF2A201B) : const Color(0xFFFFFFFF);
    final border = isDark ? const Color(0xFF4D3B31) : const Color(0xFFDECDB8);
    final fg = isDark ? const Color(0xFFF7C644) : const Color(0xFF5C2412);

    return Tooltip(
      message: themeController.buttonText,
      child: Material(
        color: bg,
        shape: compact
            ? CircleBorder(side: BorderSide(color: border, width: 1))
            : StadiumBorder(side: BorderSide(color: border, width: 1)),
        elevation: 1,
        shadowColor: Colors.black26,
        child: InkWell(
          onTap: () => themeController.toggleTheme(),
          customBorder: compact ? const CircleBorder() : const StadiumBorder(),
          child: compact
              ? SizedBox(
                  width: 40,
                  height: 40,
                  child: Center(
                    child: RpIcon(
                      isDark ? 'SUN' : 'MOON',
                      size: 16,
                      color: fg,
                    ),
                  ),
                )
              : ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 34),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        RpIcon(
                          isDark ? 'SUN' : 'MOON',
                          size: 16,
                          color: fg,
                        ),
                        const SizedBox(width: 7),
                        Text(
                          themeController.buttonText,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: fg,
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
