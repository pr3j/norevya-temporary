import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:norevya/domain/entities/ai_settings.dart';
import 'package:norevya/providers/repository_providers.dart';

part 'ai_settings_controller.g.dart';

@riverpod
class AiSettingsController extends _$AiSettingsController {
  @override
  FutureOr<void> build() {}

  Future<bool> updateSettings(AiSettings settings) async {
    state = const AsyncLoading();
    final result = await ref.read(aiSettingsRepositoryProvider).update(settings);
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

  Future<bool> saveApiKey(String key) async {
    state = const AsyncLoading();
    final result = await ref.read(aiSettingsRepositoryProvider).saveApiKey(key);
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

  Future<bool> deleteApiKey() async {
    state = const AsyncLoading();
    final result = await ref.read(aiSettingsRepositoryProvider).deleteApiKey();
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

  Future<bool> testConnection() async {
    state = const AsyncLoading();
    final ok = await ref.read(aiSettingsRepositoryProvider).testConnection();
    state = const AsyncData(null);
    return ok;
  }

  Future<bool> clearChatHistory() async {
    final result = await ref.read(aiConversationRepositoryProvider).clearHistory();
    return result.isSuccess;
  }
}
