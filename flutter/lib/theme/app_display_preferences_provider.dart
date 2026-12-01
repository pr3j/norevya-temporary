import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'app_display_preferences_provider.g.dart';

enum AppAccentColor { clay, moss, inkBlue, plum }

extension AppAccentColorLabel on AppAccentColor {
  String get label => switch (this) {
        AppAccentColor.clay => 'Clay',
        AppAccentColor.moss => 'Moss',
        AppAccentColor.inkBlue => 'Ink blue',
        AppAccentColor.plum => 'Plum',
      };
}

enum AppDensityPreference { comfortable, compact }

extension AppDensityPreferenceLabel on AppDensityPreference {
  String get label => switch (this) {
        AppDensityPreference.comfortable => 'Comfortable',
        AppDensityPreference.compact => 'Compact',
      };
}

class AppDisplayPreferences {
  const AppDisplayPreferences({
    this.accentColor = AppAccentColor.clay,
    this.density = AppDensityPreference.comfortable,
    this.reduceMotion = false,
  });

  final AppAccentColor accentColor;
  final AppDensityPreference density;
  final bool reduceMotion;

  AppDisplayPreferences copyWith({AppAccentColor? accentColor, AppDensityPreference? density, bool? reduceMotion}) {
    return AppDisplayPreferences(
      accentColor: accentColor ?? this.accentColor,
      density: density ?? this.density,
      reduceMotion: reduceMotion ?? this.reduceMotion,
    );
  }
}

const _accentKey = 'norevya.display.accentColor';
const _densityKey = 'norevya.display.density';
const _reduceMotionKey = 'norevya.display.reduceMotion';

/// Device-level display preferences — deliberately kept in
/// shared_preferences, not the exportable UserPreferences table, since
/// these are about this device's screen, not portable library data.
@Riverpod(keepAlive: true)
class AppDisplayPreferencesController extends _$AppDisplayPreferencesController {
  @override
  AppDisplayPreferences build() {
    _restore();
    return const AppDisplayPreferences();
  }

  Future<void> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    final accentName = prefs.getString(_accentKey);
    final densityName = prefs.getString(_densityKey);
    final reduceMotion = prefs.getBool(_reduceMotionKey) ?? false;

    state = AppDisplayPreferences(
      accentColor: AppAccentColor.values.firstWhere(
        (a) => a.name == accentName,
        orElse: () => AppAccentColor.clay,
      ),
      density: AppDensityPreference.values.firstWhere(
        (d) => d.name == densityName,
        orElse: () => AppDensityPreference.comfortable,
      ),
      reduceMotion: reduceMotion,
    );
  }

  Future<void> setAccentColor(AppAccentColor accent) async {
    state = state.copyWith(accentColor: accent);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_accentKey, accent.name);
  }

  Future<void> setDensity(AppDensityPreference density) async {
    state = state.copyWith(density: density);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_densityKey, density.name);
  }

  Future<void> setReduceMotion(bool value) async {
    state = state.copyWith(reduceMotion: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_reduceMotionKey, value);
  }
}

extension AppAccentColorToken on AppAccentColor {
  Color swatch(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return switch (this) {
      AppAccentColor.clay => isDark ? const Color(0xFFE0A183) : const Color(0xFFB0603E),
      AppAccentColor.moss => isDark ? const Color(0xFFB0C2A2) : const Color(0xFF66765A),
      AppAccentColor.inkBlue => isDark ? const Color(0xFFA9C6E8) : const Color(0xFF4A6785),
      AppAccentColor.plum => isDark ? const Color(0xFFD9A8C4) : const Color(0xFF8B5A7A),
    };
  }
}
