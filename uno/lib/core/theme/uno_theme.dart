import 'package:flutter/material.dart';

/// Original typography and palette from `uno_vertical`.
class UnoTheme {
  const UnoTheme._();

  static const String fontFamily = 'bpreplaybold';

  static const Color backdropBlue = Color(0xFF0E6BDD);
  static const Color panelBlue = Color(0xFF0070EC);
  static const Color panelDarkBlue = Color(0xFF0A55B2);
  static const Color highlightOrange = Color(0xFFFF7F0B);
  static const Color white = Color(0xFFFFFFFF);

  static TextStyle textStyle({
    required double fontSize,
    Color color = white,
    double? height,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: fontSize,
      color: color,
      height: height,
      decoration: TextDecoration.none,
    );
  }
}
