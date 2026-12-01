import 'package:uuid/uuid.dart';
import 'package:norevya/core/errors/failure.dart';
import 'package:norevya/core/result/result.dart';
import 'package:norevya/data/local/database/daos/book_dao.dart';
import 'package:norevya/data/local/database/daos/learning_goal_dao.dart';
import 'package:norevya/data/local/database/tables/learning_stages_table.dart';
import 'package:norevya/data/mappers/book_mapper.dart';
import 'package:norevya/data/mappers/learning_goal_mapper.dart';
import 'package:norevya/domain/entities/book.dart';
import 'package:norevya/domain/entities/learning_goal.dart';
import 'package:norevya/domain/entities/learning_stage.dart';
import 'package:norevya/domain/repositories/learning_goal_repository.dart';

class LearningGoalRepositoryImpl implements LearningGoalRepository {
  LearningGoalRepositoryImpl(this._dao, this._bookDao);
  final LearningGoalDao _dao;
  final BookDao _bookDao;

  @override
  Stream<List<LearningGoal>> watchAll() {
    return _dao.watchAllGoals().map((rows) => rows.map(learningGoalFromRow).toList());
  }

  @override
  Stream<LearningGoal?> watchById(String id) {
    return _dao.watchGoal(id).map((row) => row == null ? null : learningGoalFromRow(row));
  }

  @override
  Stream<List<LearningStage>> watchStages(String goalId) {
    return _dao.watchStagesForGoal(goalId).map((rows) => rows.map(learningStageFromRow).toList());
  }

  @override
  Stream<List<Book>> watchLinkedBooks(String goalId) {
    return _dao.watchBooksForGoal(goalId).asyncMap((rows) async {
      final books = <Book>[];
      for (final row in rows) {
        final authors = await _bookDao.authorsForBook(row.id);
        books.add(bookFromRow(row, authors.map((a) => a.name).toList()));
      }
      return books;
    });
  }

  @override
  Future<Result<void>> save(LearningGoal goal) async {
    try {
      final isNew = await _dao.watchGoal(goal.id).first == null;
      await _dao.upsertGoal(learningGoalToCompanion(goal));
      if (isNew) {
        for (var i = 0; i < standardLearningStageNames.length; i++) {
          await addStage(goal.id, standardLearningStageNames[i]);
        }
      }
      return const Success(null);
    } catch (e) {
      return ResultError(DatabaseFailure('Could not save this learning goal', cause: e));
    }
  }

  @override
  Future<Result<void>> addStage(String goalId, String name) async {
    try {
      final order = await _dao.nextStageOrder(goalId);
      await _dao.insertStage(
        LearningStagesTableCompanion.insert(id: const Uuid().v4(), learningGoalId: goalId, sortOrder: order, name: name),
      );
      return const Success(null);
    } catch (e) {
      return ResultError(DatabaseFailure('Could not add that stage', cause: e));
    }
  }

  @override
  Future<Result<void>> setStageCompleted(String stageId, bool completed) async {
    try {
      await _dao.setStageCompleted(stageId, completed);
      return const Success(null);
    } catch (e) {
      return ResultError(DatabaseFailure('Could not update that stage', cause: e));
    }
  }

  @override
  Future<Result<void>> deleteStage(String stageId) async {
    try {
      await _dao.deleteStage(stageId);
      return const Success(null);
    } catch (e) {
      return ResultError(DatabaseFailure('Could not remove that stage', cause: e));
    }
  }

  @override
  Future<Result<void>> linkBook(String goalId, String bookId) async {
    try {
      await _dao.linkBook(goalId, bookId);
      return const Success(null);
    } catch (e) {
      return ResultError(DatabaseFailure('Could not link that book', cause: e));
    }
  }

  @override
  Future<Result<void>> unlinkBook(String goalId, String bookId) async {
    try {
      await _dao.unlinkBook(goalId, bookId);
      return const Success(null);
    } catch (e) {
      return ResultError(DatabaseFailure('Could not unlink that book', cause: e));
    }
  }

  @override
  Future<Result<void>> deleteGoal(String id) async {
    try {
      await _dao.deleteGoal(id);
      return const Success(null);
    } catch (e) {
      return ResultError(DatabaseFailure('Could not delete this learning goal', cause: e));
    }
  }
}
