import 'package:flutter/material.dart';

class RpColors {
  final bool isDark;

  const RpColors._(this.isDark);

  factory RpColors.of(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return RpColors._(isDark);
  }

  factory RpColors.fromDark(bool isDark) => RpColors._(isDark);

  Color get bg => isDark ? const Color(0xFF16110F) : const Color(0xFFFAF6F0);
  Color get card => isDark ? const Color(0xFF211A16) : const Color(0xFFFFFFFF);
  Color get rowCard =>
      isDark ? const Color(0xFF241C18) : const Color(0xFFFFFFFF);
  Color get dialog =>
      isDark ? const Color(0xFF241C18) : const Color(0xFFFFFFFF);

  Color get ink => isDark ? const Color(0xFFFAF3EA) : const Color(0xFF2C1810);
  Color get inkWarm =>
      isDark ? const Color(0xFFFAF3EA) : const Color(0xFF3D1D12);
  Color get inkSecondary =>
      isDark ? const Color(0xFFC9B4A4) : const Color(0xFF5C4334);
  Color get label => isDark ? const Color(0xFFE3D3C3) : const Color(0xFF5C3D2E);
  Color get muted => isDark ? const Color(0xFFBFA999) : const Color(0xFF755B4C);
  Color get mutedAlt =>
      isDark ? const Color(0xFFBFA999) : const Color(0xFF7D6252);
  Color get subtle =>
      isDark ? const Color(0xFFBFA999) : const Color(0xFF8A6F5E);
  Color get placeholder =>
      isDark ? const Color(0xFF9C8678) : const Color(0xFF9A8272);

  Color get border =>
      isDark ? const Color(0xFF3D2F27) : const Color(0xFFE4D6C4);
  Color get rowBorder =>
      isDark ? const Color(0xFF3D2F27) : const Color(0xFFE7DACA);
  Color get divider =>
      isDark ? const Color(0xFF3D2F27) : const Color(0xFFE7DAC9);
  Color get dividerSoft =>
      isDark ? const Color(0xFF352922) : const Color(0xFFEFE5D8);
  Color get dialogBorder =>
      isDark ? const Color(0xFF4A3930) : const Color(0xFFDECDB8);

  Color get inputBg =>
      isDark ? const Color(0xFF2D231E) : const Color(0xFFFDFBF7);
  Color get inputFocusBg =>
      isDark ? const Color(0xFF352923) : const Color(0xFFFFFFFF);
  Color get inputBorder =>
      isDark ? const Color(0xFF4D3C33) : const Color(0xFFD9C8B4);
  Color get inputFocusBorder =>
      isDark ? const Color(0xFFF7C644) : const Color(0xFFD9321F);

  Color get readonlyBg =>
      isDark ? const Color(0xFF332721) : const Color(0xFFF1E7DA);
  Color get readonlyBorder =>
      isDark ? const Color(0xFF4B3A31) : const Color(0xFFDFCEBA);
  Color get readonlyText =>
      isDark ? const Color(0xFFF2E2D0) : const Color(0xFF4A2516);

  Color get subBoxBg =>
      isDark ? const Color(0xFF2B221D) : const Color(0xFFFAF4EC);
  Color get subBoxBorder =>
      isDark ? const Color(0xFF3D2F27) : const Color(0xFFEADCCB);

  Color get red => isDark ? const Color(0xFFE33E2B) : const Color(0xFFD9321F);
  Color get redHover =>
      isDark ? const Color(0xFFC92E1C) : const Color(0xFFB52616);
  Color get redText =>
      isDark ? const Color(0xFFFF8274) : const Color(0xFFC92A18);
  Color get priceAccent =>
      isDark ? const Color(0xFFF7C644) : const Color(0xFFB52616);

  Color get gold => const Color(0xFFF7C644);
  Color get goldSoft => const Color(0xFFFDE3A7);

  Color get green => isDark ? const Color(0xFF46993B) : const Color(0xFF3F8C35);
  Color get greenText =>
      isDark ? const Color(0xFF70D465) : const Color(0xFF38802E);

  Color get badgeGreenBg =>
      isDark ? const Color(0xFF1D351A) : const Color(0xFFE6F4E3);
  Color get badgeGreenBorder =>
      isDark ? const Color(0xFF33612D) : const Color(0xFFB9DFB3);
  Color get badgeGreenText =>
      isDark ? const Color(0xFF7FE075) : const Color(0xFF2E7326);

  Color get badgeRedBg =>
      isDark ? const Color(0xFF3D1C19) : const Color(0xFFFDECEA);
  Color get badgeRedBorder =>
      isDark ? const Color(0xFF6E302A) : const Color(0xFFF5B7B1);
  Color get badgeRedText =>
      isDark ? const Color(0xFFFF8E82) : const Color(0xFFC92A18);

  Color get orangeBtnBg =>
      isDark ? const Color(0xFF3A281A) : const Color(0xFFFFF4E4);
  Color get orangeBtnBorder =>
      isDark ? const Color(0xFF6B4828) : const Color(0xFFF2C794);
  Color get orangeBtnText =>
      isDark ? const Color(0xFFF7C644) : const Color(0xFFA84A10);

  Color get secBtnBg =>
      isDark ? const Color(0xFF2B211C) : const Color(0xFFFFFFFF);
  Color get secBtnBorder =>
      isDark ? const Color(0xFF4F3E35) : const Color(0xFFD9C8B4);
  Color get secBtnText =>
      isDark ? const Color(0xFFE8D8C8) : const Color(0xFF5C3D2E);

  Color get backdrop => isDark
      ? const Color.fromRGBO(8, 5, 4, 0.58)
      : const Color.fromRGBO(24, 14, 10, 0.42);

  List<BoxShadow> get cardShadow => isDark
      ? const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.42),
            blurRadius: 18,
            offset: Offset(0, 4),
          ),
        ]
      : const [
          BoxShadow(
            color: Color.fromRGBO(61, 22, 10, 0.05),
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ];

  BoxDecoration get cardDecoration => BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border, width: 1.2),
        boxShadow: cardShadow,
      );

  BoxDecoration get mobileCardDecoration => BoxDecoration(
        color: rowCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: rowBorder, width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.05),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      );

  InputDecoration inputDecoration({
    String? hintText,
    bool readOnly = false,
  }) {
    final fill = readOnly ? readonlyBg : inputBg;
    final bColor = readOnly ? readonlyBorder : inputBorder;
    return InputDecoration(
      isDense: true,
      filled: true,
      fillColor: fill,
      hintText: hintText,
      hintStyle: TextStyle(
        color: placeholder,
        fontSize: 14,
        fontWeight: FontWeight.normal,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(7),
        borderSide: BorderSide(color: bColor, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(7),
        borderSide: BorderSide(
          color: readOnly ? bColor : inputFocusBorder,
          width: readOnly ? 1 : 1.5,
        ),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(7),
        borderSide: BorderSide(color: bColor, width: 1),
      ),
    );
  }
}

ThemeData buildRpTheme(bool isDark) {
  final c = RpColors.fromDark(isDark);
  return ThemeData(
    useMaterial3: true,
    brightness: isDark ? Brightness.dark : Brightness.light,
    scaffoldBackgroundColor: c.bg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFFD9321F),
      brightness: isDark ? Brightness.dark : Brightness.light,
      surface: c.card,
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: c.inputFocusBorder,
      selectionColor: c.inputFocusBorder.withValues(alpha: 0.25),
      selectionHandleColor: c.inputFocusBorder,
    ),
  );
}
