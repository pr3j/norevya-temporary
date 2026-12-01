import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:norevya/domain/entities/user_preferences.dart';
import 'package:norevya/providers/repository_providers.dart';

part 'user_preferences_controller.g.dart';

@riverpod
class UserPreferencesController extends _$UserPreferencesController {
  @override
  FutureOr<void> build() {}

  Future<bool> update(UserPreferences preferences) async {
    state = const AsyncLoading();
    final result = await ref.read(userPreferencesRepositoryProvider).update(preferences);
    return result.when(
      success: (_) {
        state = const AsyncData(null);
        return true;
      },
      failure: (f) {
        state = AsyncError(f, StackTrace.current);
        return false;
      },
    );
  }
}
