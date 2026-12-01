import 'package:freezed_annotation/freezed_annotation.dart';

part 'learning_stage.freezed.dart';

/// Seeded automatically when a goal is created; the user can add more or
/// remove any of them afterward — nothing here is fixed.
const List<String> standardLearningStageNames = [
  'Orientation',
  'Foundations',
  'Core concepts',
  'Practice',
  'Deeper study',
  'Review or project',
];

@freezed
class LearningStage with _$LearningStage {
  const factory LearningStage({
    required String id,
    required String learningGoalId,
    required int sortOrder,
    required String name,
    String? description,
    @Default(false) bool completed,
  }) = _LearningStage;
}
