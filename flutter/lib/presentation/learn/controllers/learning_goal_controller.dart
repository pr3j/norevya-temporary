import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:norevya/domain/entities/learning_goal.dart';
import 'package:norevya/providers/repository_providers.dart';

part 'learning_goal_controller.g.dart';

@riverpod
class LearningGoalController extends _$LearningGoalController {
  @override
  FutureOr<void> build() {}

  Future<bool> save(LearningGoal goal) async {
    state = const AsyncLoading();
    final result = await ref.read(learningGoalRepositoryProvider).save(goal);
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

  Future<void> addStage(String goalId, String name) async {
    await ref.read(learningGoalRepositoryProvider).addStage(goalId, name);
  }

  Future<void> setStageCompleted(String stageId, bool completed) async {
    await ref.read(learningGoalRepositoryProvider).setStageCompleted(stageId, completed);
  }

  Future<void> deleteStage(String stageId) async {
    await ref.read(learningGoalRepositoryProvider).deleteStage(stageId);
  }

  Future<void> linkBook(String goalId, String bookId) async {
    await ref.read(learningGoalRepositoryProvider).linkBook(goalId, bookId);
  }

  Future<void> unlinkBook(String goalId, String bookId) async {
    await ref.read(learningGoalRepositoryProvider).unlinkBook(goalId, bookId);
  }

  Future<bool> deleteGoal(String id) async {
    state = const AsyncLoading();
    final result = await ref.read(learningGoalRepositoryProvider).deleteGoal(id);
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
