import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'notification_preferences_provider.g.dart';

class NotificationPreferences {
  const NotificationPreferences({
    this.readingRemindersEnabled = false,
    this.learningRemindersEnabled = false,
    this.quietHoursStart = '21:00',
    this.quietHoursEnd = '08:00',
  });

  final bool readingRemindersEnabled;
  final bool learningRemindersEnabled;
  final String quietHoursStart;
  final String quietHoursEnd;

  NotificationPreferences copyWith({
    bool? readingRemindersEnabled,
    bool? learningRemindersEnabled,
    String? quietHoursStart,
    String? quietHoursEnd,
  }) {
    return NotificationPreferences(
      readingRemindersEnabled: readingRemindersEnabled ?? this.readingRemindersEnabled,
      learningRemindersEnabled: learningRemindersEnabled ?? this.learningRemindersEnabled,
      quietHoursStart: quietHoursStart ?? this.quietHoursStart,
      quietHoursEnd: quietHoursEnd ?? this.quietHoursEnd,
    );
  }
}

const _readingKey = 'norevya.notifications.reading';
const _learningKey = 'norevya.notifications.learning';
const _quietStartKey = 'norevya.notifications.quietStart';
const _quietEndKey = 'norevya.notifications.quietEnd';

/// Off by default, exactly per spec. NOTE: this stores the preference
/// only — it is not yet wired to flutter_local_notifications, so no
/// actual OS notification is scheduled or fired from these toggles. That
/// wiring needs a physical device/emulator to verify permission prompts
/// and delivery, which isn't possible to confirm from this environment,
/// so it's flagged here rather than silently implied to work.
@Riverpod(keepAlive: true)
class NotificationPreferencesController extends _$NotificationPreferencesController {
  @override
  NotificationPreferences build() {
    _restore();
    return const NotificationPreferences();
  }

  Future<void> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    state = NotificationPreferences(
      readingRemindersEnabled: prefs.getBool(_readingKey) ?? false,
      learningRemindersEnabled: prefs.getBool(_learningKey) ?? false,
      quietHoursStart: prefs.getString(_quietStartKey) ?? '21:00',
      quietHoursEnd: prefs.getString(_quietEndKey) ?? '08:00',
    );
  }

  Future<void> setReadingReminders(bool value) async {
    state = state.copyWith(readingRemindersEnabled: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_readingKey, value);
  }

  Future<void> setLearningReminders(bool value) async {
    state = state.copyWith(learningRemindersEnabled: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_learningKey, value);
  }

  Future<void> setQuietHours(String start, String end) async {
    state = state.copyWith(quietHoursStart: start, quietHoursEnd: end);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_quietStartKey, start);
    await prefs.setString(_quietEndKey, end);
  }
}
