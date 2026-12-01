import 'package:shared_preferences/shared_preferences.dart';

/// Tracks whether the user has been through (or explicitly skipped)
/// onboarding — device-level, not portable library content.
class OnboardingService {
  static const _key = 'norevya.onboarding.completed';

  Future<bool> hasCompletedOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_key) ?? false;
  }

  Future<void> markCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, true);
  }
}
