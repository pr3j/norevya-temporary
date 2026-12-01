import 'package:norevya/core/result/result.dart';
import 'package:norevya/domain/entities/book.dart';
import 'package:norevya/domain/entities/learning_goal.dart';
import 'package:norevya/domain/entities/learning_stage.dart';

abstract interface class LearningGoalRepository {
  Stream<List<LearningGoal>> watchAll();
  Stream<LearningGoal?> watchById(String id);
  Stream<List<LearningStage>> watchStages(String goalId);
  Stream<List<Book>> watchLinkedBooks(String goalId);
  Future<Result<void>> save(LearningGoal goal);
  Future<Result<void>> addStage(String goalId, String name);
  Future<Result<void>> setStageCompleted(String stageId, bool completed);
  Future<Result<void>> deleteStage(String stageId);
  Future<Result<void>> linkBook(String goalId, String bookId);
  Future<Result<void>> unlinkBook(String goalId, String bookId);
  Future<Result<void>> deleteGoal(String id);
}
