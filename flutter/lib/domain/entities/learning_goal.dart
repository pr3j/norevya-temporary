import 'package:freezed_annotation/freezed_annotation.dart';

part 'learning_goal.freezed.dart';

@freezed
class LearningGoal with _$LearningGoal {
  const factory LearningGoal({
    required String id,
    required String title,
    String? description,
    String? currentLevel,
    String? desiredOutcome,
    int? weeklyMinutesAvailable,
    String? nextAction,
    String? notes,
    DateTime? targetDate,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _LearningGoal;
}
