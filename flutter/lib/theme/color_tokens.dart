import 'package:flutter/painting.dart';

/// Raw brand palette. Calm, warm, literary — deliberately muted rather
/// than saturated Material defaults. `clay` is the primary accent,
/// `moss` a secondary accent used sparingly (mood tags, secondary chips).
class NorevyaColorTokens {
  NorevyaColorTokens._();

  // --- Light ---
  static const Color backgroundLight = Color(0xFFFBF7F2);
  static const Color surfaceLight = Color(0xFFF5EFE6);
  static const Color surfaceContainerLight = Color(0xFFF1EAE0);
  static const Color outlineLight = Color(0xFFE1D6C8);
  static const Color inkLight = Color(0xFF25211C);
  static const Color inkMutedLight = Color(0xFF5C564D);

  static const Color clayLight = Color(0xFFB0603E);
  static const Color onClayLight = Color(0xFFFFFFFF);
  static const Color clayContainerLight = Color(0xFFF3DACB);
  static const Color onClayContainerLight = Color(0xFF3B1D0F);

  static const Color mossLight = Color(0xFF66765A);
  static const Color onMossLight = Color(0xFFFFFFFF);
  static const Color mossContainerLight = Color(0xFFDCE6D3);
  static const Color onMossContainerLight = Color(0xFF1D2617);

  static const Color errorLight = Color(0xFFBA1A1A);
  static const Color onErrorLight = Color(0xFFFFFFFF);

  // --- Dark ---
  static const Color backgroundDark = Color(0xFF1D1B18);
  static const Color surfaceDark = Color(0xFF25231F);
  static const Color surfaceContainerDark = Color(0xFF2B2824);
  static const Color outlineDark = Color(0xFF433E37);
  static const Color inkDark = Color(0xFFF1EBE2);
  static const Color inkMutedDark = Color(0xFFC8BFB2);

  static const Color clayDark = Color(0xFFE0A183);
  static const Color onClayDark = Color(0xFF4A2413);
  static const Color clayContainerDark = Color(0xFF5F311C);
  static const Color onClayContainerDark = Color(0xFFF3DACB);

  static const Color mossDark = Color(0xFFB0C2A2);
  static const Color onMossDark = Color(0xFF2C3824);
  static const Color mossContainerDark = Color(0xFF3F4F35);
  static const Color onMossContainerDark = Color(0xFFDCE6D3);

  static const Color errorDark = Color(0xFFFFB4AB);
  static const Color onErrorDark = Color(0xFF690005);

  // --- Ink-blue accent (alternate) ---
  static const Color inkBlueLight = Color(0xFF4A6785);
  static const Color onInkBlueLight = Color(0xFFFFFFFF);
  static const Color inkBlueContainerLight = Color(0xFFD6E4F0);
  static const Color onInkBlueContainerLight = Color(0xFF16283A);
  static const Color inkBlueDark = Color(0xFFA9C6E8);
  static const Color onInkBlueDark = Color(0xFF0F2A3F);
  static const Color inkBlueContainerDark = Color(0xFF2C4A63);
  static const Color onInkBlueContainerDark = Color(0xFFD6E4F0);

  // --- Plum accent (alternate) ---
  static const Color plumLight = Color(0xFF8B5A7A);
  static const Color onPlumLight = Color(0xFFFFFFFF);
  static const Color plumContainerLight = Color(0xFFF0DCE8);
  static const Color onPlumContainerLight = Color(0xFF3B1830);
  static const Color plumDark = Color(0xFFD9A8C4);
  static const Color onPlumDark = Color(0xFF4A2038);
  static const Color plumContainerDark = Color(0xFF5C3448);
  static const Color onPlumContainerDark = Color(0xFFF0DCE8);
}
