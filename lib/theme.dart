import 'package:flutter/material.dart';

/// DeskFit tokens, taken from the logo: navy + orange.
/// (Names kept from v1 so other files keep working:
///  ink = navy, ruler = orange, wood* = soft blue tints.)
class Ds {
  static const ink = Color(0xFF07287F);
  static const ruler = Color(0xFFFF914D);
  static const rulerSoft = Color(0xFFFFE6D3);
  static const wood = Color(0xFF4A63A8);
  static const woodSoft = Color(0xFFE4EAF8);
  static const woodDark = Color(0xFF07287F);
  static const bg = Color(0xFFF2F5FB);
  static const line = Color(0xFFD5DDF0);
  static const muted = Color(0xFF5C6A8A);
  static const error = Color(0xFFB3261E);
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: Ds.ink).copyWith(
    primary: Ds.ink,
    onPrimary: Colors.white,
    secondary: Ds.ruler,
    onSecondary: Ds.ink,
    surface: Colors.white,
    onSurface: Ds.ink,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: Ds.bg,
    appBarTheme: const AppBarTheme(
      backgroundColor: Ds.ink,
      foregroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: Colors.white,
          letterSpacing: -0.3),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: Ds.ruler,
        foregroundColor: Ds.ink,
        disabledBackgroundColor: Ds.rulerSoft,
        minimumSize: const Size.fromHeight(54),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: Ds.ink),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Ds.ink,
      contentTextStyle: TextStyle(color: Colors.white, fontSize: 14),
    ),
  );
}

/// 189000 -> "189,000₮"
String money(num v) {
  final s = v.round().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return '$b₮';
}

BoxDecoration deskPanel({Color color = Colors.white}) => BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: Ds.line),
    );

InputDecoration deskInput(String label, {String? suffix}) {
  OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: c, width: w),
      );
  return InputDecoration(
    labelText: label,
    suffixText: suffix,
    filled: true,
    fillColor: Colors.white,
    border: border(Ds.line),
    enabledBorder: border(Ds.line),
    focusedBorder: border(Ds.ink, 2),
  );
}
