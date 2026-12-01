import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:norevya/domain/entities/resource.dart';
import 'package:norevya/providers/repository_providers.dart';

part 'resource_controller.g.dart';

@riverpod
class ResourceController extends _$ResourceController {
  @override
  FutureOr<void> build() {}

  Future<bool> create({
    required String title,
    required String url,
    required ResourceType type,
    String? description,
    String? creator,
    String? learningGoalId,
    String? bookId,
  }) async {
    state = const AsyncLoading();
    final result = await ref.read(resourceRepositoryProvider).create(
          title: title,
          url: url,
          type: type,
          description: description,
          creator: creator,
          learningGoalId: learningGoalId,
          bookId: bookId,
        );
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

  Future<void> setCompleted(String resourceId, bool completed) async {
    await ref.read(resourceRepositoryProvider).setCompleted(resourceId, completed);
  }

  Future<void> delete(String id) async {
    await ref.read(resourceRepositoryProvider).delete(id);
  }
}
