import 'package:flutter/material.dart';

/// Fraunces (serif, literary) for display/headline/title.
/// Inter (sans, highly legible) for titleMedium/body/label.
/// If the font assets aren't bundled yet, these family names simply
/// fall back to the platform default — nothing breaks.
class NorevyaTypography {
  NorevyaTypography._();

  static const _display = 'Fraunces';
  static const _body = 'Inter';

  static const TextTheme textTheme = TextTheme(
    displayLarge: TextStyle(fontFamily: _display, fontSize: 45, fontWeight: FontWeight.w600, height: 1.15, letterSpacing: -0.2),
    displayMedium: TextStyle(fontFamily: _display, fontSize: 36, fontWeight: FontWeight.w600, height: 1.18),
    displaySmall: TextStyle(fontFamily: _display, fontSize: 30, fontWeight: FontWeight.w600, height: 1.2),
    headlineLarge: TextStyle(fontFamily: _display, fontSize: 28, fontWeight: FontWeight.w600, height: 1.22),
    headlineMedium: TextStyle(fontFamily: _display, fontSize: 24, fontWeight: FontWeight.w600, height: 1.25),
    headlineSmall: TextStyle(fontFamily: _display, fontSize: 20, fontWeight: FontWeight.w600, height: 1.28),
    titleLarge: TextStyle(fontFamily: _display, fontSize: 20, fontWeight: FontWeight.w500, height: 1.3),
    titleMedium: TextStyle(fontFamily: _body, fontSize: 16, fontWeight: FontWeight.w600, height: 1.3, letterSpacing: 0.1),
    titleSmall: TextStyle(fontFamily: _body, fontSize: 14, fontWeight: FontWeight.w600, height: 1.3, letterSpacing: 0.1),
    bodyLarge: TextStyle(fontFamily: _body, fontSize: 16, height: 1.5, letterSpacing: 0.15),
    bodyMedium: TextStyle(fontFamily: _body, fontSize: 14, height: 1.5, letterSpacing: 0.15),
    bodySmall: TextStyle(fontFamily: _body, fontSize: 12, height: 1.4, letterSpacing: 0.2),
    labelLarge: TextStyle(fontFamily: _body, fontSize: 14, fontWeight: FontWeight.w600, height: 1.3, letterSpacing: 0.1),
    labelMedium: TextStyle(fontFamily: _body, fontSize: 12, fontWeight: FontWeight.w600, height: 1.3, letterSpacing: 0.2),
    labelSmall: TextStyle(fontFamily: _body, fontSize: 11, fontWeight: FontWeight.w600, height: 1.3, letterSpacing: 0.2),
  );
}
