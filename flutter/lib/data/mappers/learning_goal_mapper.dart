import 'package:drift/drift.dart' show Value;
import 'package:norevya/data/local/database/norevya_database.dart';
import 'package:norevya/data/local/database/tables/learning_goals_table.dart';
import 'package:norevya/domain/entities/learning_goal.dart';
import 'package:norevya/domain/entities/learning_stage.dart';

LearningGoal learningGoalFromRow(LearningGoalRow row) {
  return LearningGoal(
    id: row.id,
    title: row.title,
    description: row.description,
    currentLevel: row.currentLevel,
    desiredOutcome: row.desiredOutcome,
    weeklyMinutesAvailable: row.weeklyMinutesAvailable,
    nextAction: row.nextAction,
    notes: row.notes,
    targetDate: row.targetDate,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  );
}

LearningGoalsTableCompanion learningGoalToCompanion(LearningGoal goal) {
  return LearningGoalsTableCompanion(
    id: Value(goal.id),
    title: Value(goal.title),
    description: Value(goal.description),
    currentLevel: Value(goal.currentLevel),
    desiredOutcome: Value(goal.desiredOutcome),
    weeklyMinutesAvailable: Value(goal.weeklyMinutesAvailable),
    nextAction: Value(goal.nextAction),
    notes: Value(goal.notes),
    targetDate: Value(goal.targetDate),
    createdAt: Value(goal.createdAt),
    updatedAt: Value(DateTime.now()),
  );
}

LearningStage learningStageFromRow(LearningStageRow row) {
  return LearningStage(
    id: row.id,
    learningGoalId: row.learningGoalId,
    sortOrder: row.sortOrder,
    name: row.name,
    description: row.description,
    completed: row.completed,
  );
}
