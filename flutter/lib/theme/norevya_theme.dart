import 'package:flutter/material.dart';
import 'package:norevya/theme/app_display_preferences_provider.dart';
import 'package:norevya/theme/color_tokens.dart';
import 'package:norevya/theme/radius.dart';
import 'package:norevya/theme/spacing.dart';
import 'package:norevya/theme/elevation.dart';
import 'package:norevya/theme/typography.dart';

class NorevyaTheme {
  NorevyaTheme._();

  static ThemeData light({AppAccentColor accent = AppAccentColor.clay, AppDensityPreference density = AppDensityPreference.comfortable}) {
    final tokens = _accentTokens(accent, Brightness.light);
    return _base(
      colorScheme: ColorScheme(
        brightness: Brightness.light,
        primary: tokens.primary,
        onPrimary: tokens.onPrimary,
        primaryContainer: tokens.primaryContainer,
        onPrimaryContainer: tokens.onPrimaryContainer,
        secondary: tokens.secondary,
        onSecondary: tokens.onSecondary,
        secondaryContainer: tokens.secondaryContainer,
        onSecondaryContainer: tokens.onSecondaryContainer,
        tertiary: tokens.secondary,
        onTertiary: tokens.onSecondary,
        error: NorevyaColorTokens.errorLight,
        onError: NorevyaColorTokens.onErrorLight,
        surface: NorevyaColorTokens.surfaceLight,
        onSurface: NorevyaColorTokens.inkLight,
        surfaceContainerLowest: NorevyaColorTokens.backgroundLight,
        surfaceContainerLow: NorevyaColorTokens.backgroundLight,
        surfaceContainer: NorevyaColorTokens.surfaceContainerLight,
        surfaceContainerHigh: NorevyaColorTokens.surfaceContainerLight,
        surfaceContainerHighest: NorevyaColorTokens.outlineLight,
        onSurfaceVariant: NorevyaColorTokens.inkMutedLight,
        outline: NorevyaColorTokens.outlineLight,
        outlineVariant: NorevyaColorTokens.outlineLight,
        shadow: Colors.black,
        scrim: Colors.black,
        inverseSurface: NorevyaColorTokens.inkLight,
        onInverseSurface: NorevyaColorTokens.backgroundLight,
        inversePrimary: _accentTokens(accent, Brightness.dark).primary,
      ),
      scaffoldBackground: NorevyaColorTokens.backgroundLight,
      density: density,
    );
  }

  static ThemeData dark({AppAccentColor accent = AppAccentColor.clay, AppDensityPreference density = AppDensityPreference.comfortable}) {
    final tokens = _accentTokens(accent, Brightness.dark);
    return _base(
      colorScheme: ColorScheme(
        brightness: Brightness.dark,
        primary: tokens.primary,
        onPrimary: tokens.onPrimary,
        primaryContainer: tokens.primaryContainer,
        onPrimaryContainer: tokens.onPrimaryContainer,
        secondary: tokens.secondary,
        onSecondary: tokens.onSecondary,
        secondaryContainer: tokens.secondaryContainer,
        onSecondaryContainer: tokens.onSecondaryContainer,
        tertiary: tokens.secondary,
        onTertiary: tokens.onSecondary,
        error: NorevyaColorTokens.errorDark,
        onError: NorevyaColorTokens.onErrorDark,
        surface: NorevyaColorTokens.surfaceDark,
        onSurface: NorevyaColorTokens.inkDark,
        surfaceContainerLowest: NorevyaColorTokens.backgroundDark,
        surfaceContainerLow: NorevyaColorTokens.backgroundDark,
        surfaceContainer: NorevyaColorTokens.surfaceContainerDark,
        surfaceContainerHigh: NorevyaColorTokens.surfaceContainerDark,
        surfaceContainerHighest: NorevyaColorTokens.outlineDark,
        onSurfaceVariant: NorevyaColorTokens.inkMutedDark,
        outline: NorevyaColorTokens.outlineDark,
        outlineVariant: NorevyaColorTokens.outlineDark,
        shadow: Colors.black,
        scrim: Colors.black,
        inverseSurface: NorevyaColorTokens.inkDark,
        onInverseSurface: NorevyaColorTokens.backgroundDark,
        inversePrimary: _accentTokens(accent, Brightness.light).primary,
      ),
      scaffoldBackground: NorevyaColorTokens.backgroundDark,
      density: density,
    );
  }

  static _AccentTokenSet _accentTokens(AppAccentColor accent, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    // Moss normally serves as the secondary accent; when the user picks
    // Moss as their primary, Clay steps in as secondary instead, so the
    // two accents are never identical.
    final secondarySet = accent == AppAccentColor.moss
        ? (isDark
            ? const _AccentTokenSet(
                primary: NorevyaColorTokens.clayDark,
                onPrimary: NorevyaColorTokens.onClayDark,
                primaryContainer: NorevyaColorTokens.clayContainerDark,
                onPrimaryContainer: NorevyaColorTokens.onClayContainerDark,
              )
            : const _AccentTokenSet(
                primary: NorevyaColorTokens.clayLight,
                onPrimary: NorevyaColorTokens.onClayLight,
                primaryContainer: NorevyaColorTokens.clayContainerLight,
                onPrimaryContainer: NorevyaColorTokens.onClayContainerLight,
              ))
        : (isDark
            ? const _AccentTokenSet(
                primary: NorevyaColorTokens.mossDark,
                onPrimary: NorevyaColorTokens.onMossDark,
                primaryContainer: NorevyaColorTokens.mossContainerDark,
                onPrimaryContainer: NorevyaColorTokens.onMossContainerDark,
              )
            : const _AccentTokenSet(
                primary: NorevyaColorTokens.mossLight,
                onPrimary: NorevyaColorTokens.onMossLight,
                primaryContainer: NorevyaColorTokens.mossContainerLight,
                onPrimaryContainer: NorevyaColorTokens.onMossContainerLight,
              ));

    final _AccentTokenSet primarySet = switch (accent) {
      AppAccentColor.clay => isDark
          ? const _AccentTokenSet(
              primary: NorevyaColorTokens.clayDark,
              onPrimary: NorevyaColorTokens.onClayDark,
              primaryContainer: NorevyaColorTokens.clayContainerDark,
              onPrimaryContainer: NorevyaColorTokens.onClayContainerDark,
            )
          : const _AccentTokenSet(
              primary: NorevyaColorTokens.clayLight,
              onPrimary: NorevyaColorTokens.onClayLight,
              primaryContainer: NorevyaColorTokens.clayContainerLight,
              onPrimaryContainer: NorevyaColorTokens.onClayContainerLight,
            ),
      AppAccentColor.moss => isDark
          ? const _AccentTokenSet(
              primary: NorevyaColorTokens.mossDark,
              onPrimary: NorevyaColorTokens.onMossDark,
              primaryContainer: NorevyaColorTokens.mossContainerDark,
              onPrimaryContainer: NorevyaColorTokens.onMossContainerDark,
            )
          : const _AccentTokenSet(
              primary: NorevyaColorTokens.mossLight,
              onPrimary: NorevyaColorTokens.onMossLight,
              primaryContainer: NorevyaColorTokens.mossContainerLight,
              onPrimaryContainer: NorevyaColorTokens.onMossContainerLight,
            ),
      AppAccentColor.inkBlue => isDark
          ? const _AccentTokenSet(
              primary: NorevyaColorTokens.inkBlueDark,
              onPrimary: NorevyaColorTokens.onInkBlueDark,
              primaryContainer: NorevyaColorTokens.inkBlueContainerDark,
              onPrimaryContainer: NorevyaColorTokens.onInkBlueContainerDark,
            )
          : const _AccentTokenSet(
              primary: NorevyaColorTokens.inkBlueLight,
              onPrimary: NorevyaColorTokens.onInkBlueLight,
              primaryContainer: NorevyaColorTokens.inkBlueContainerLight,
              onPrimaryContainer: NorevyaColorTokens.onInkBlueContainerLight,
            ),
      AppAccentColor.plum => isDark
          ? const _AccentTokenSet(
              primary: NorevyaColorTokens.plumDark,
              onPrimary: NorevyaColorTokens.onPlumDark,
              primaryContainer: NorevyaColorTokens.plumContainerDark,
              onPrimaryContainer: NorevyaColorTokens.onPlumContainerDark,
            )
          : const _AccentTokenSet(
              primary: NorevyaColorTokens.plumLight,
              onPrimary: NorevyaColorTokens.onPlumLight,
              primaryContainer: NorevyaColorTokens.plumContainerLight,
              onPrimaryContainer: NorevyaColorTokens.onPlumContainerLight,
            ),
    };

    return _AccentTokenSet(
      primary: primarySet.primary,
      onPrimary: primarySet.onPrimary,
      primaryContainer: primarySet.primaryContainer,
      onPrimaryContainer: primarySet.onPrimaryContainer,
      secondary: secondarySet.primary,
      onSecondary: secondarySet.onPrimary,
      secondaryContainer: secondarySet.primaryContainer,
      onSecondaryContainer: secondarySet.onPrimaryContainer,
    );
  }

  static ThemeData _base({
    required ColorScheme colorScheme,
    required Color scaffoldBackground,
    required AppDensityPreference density,
  }) {
    final textTheme = NorevyaTypography.textTheme;
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBackground,
      textTheme: textTheme,
      visualDensity: density == AppDensityPreference.compact ? VisualDensity.compact : VisualDensity.comfortable,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBackground,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.headlineSmall?.copyWith(color: colorScheme.onSurface),
      ),
      cardTheme: CardThemeData(
        elevation: NorevyaElevation.level0,
        color: colorScheme.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: NorevyaRadius.lgRadius,
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(borderRadius: NorevyaRadius.mdRadius),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(borderRadius: NorevyaRadius.mdRadius),
          side: BorderSide(color: colorScheme.outline),
          textStyle: textTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainer,
        border: OutlineInputBorder(
          borderRadius: NorevyaRadius.mdRadius,
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: NorevyaSpacing.md,
          vertical: NorevyaSpacing.md,
        ),
      ),
      dividerTheme: DividerThemeData(color: colorScheme.outlineVariant, thickness: 1, space: 1),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scaffoldBackground,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        indicatorColor: colorScheme.primaryContainer,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colorScheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(borderRadius: NorevyaRadius.lgRadius),
      ),
    );
  }
}

class _AccentTokenSet {
  const _AccentTokenSet({
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    this.secondary = Colors.transparent,
    this.onSecondary = Colors.transparent,
    this.secondaryContainer = Colors.transparent,
    this.onSecondaryContainer = Colors.transparent,
  });
  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color secondary;
  final Color onSecondary;
  final Color secondaryContainer;
  final Color onSecondaryContainer;
}
