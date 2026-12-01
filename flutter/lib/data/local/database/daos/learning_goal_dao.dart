import 'package:drift/drift.dart';
import 'package:norevya/data/local/database/norevya_database.dart';
import 'package:norevya/data/local/database/tables/books_table.dart';
import 'package:norevya/data/local/database/tables/learning_goal_books_table.dart';
import 'package:norevya/data/local/database/tables/learning_goal_resources_table.dart';
import 'package:norevya/data/local/database/tables/learning_goals_table.dart';
import 'package:norevya/data/local/database/tables/learning_stages_table.dart';

part 'learning_goal_dao.g.dart';

@DriftAccessor(tables: [LearningGoalsTable, LearningStagesTable, LearningGoalBooksTable, BooksTable, LearningGoalResourcesTable])
class LearningGoalDao extends DatabaseAccessor<NorevyaDatabase> with _$LearningGoalDaoMixin {
  LearningGoalDao(super.db);

  Stream<List<LearningGoalRow>> watchAllGoals() {
    return (select(learningGoalsTable)..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).watch();
  }

  Stream<LearningGoalRow?> watchGoal(String id) {
    return (select(learningGoalsTable)..where((t) => t.id.equals(id))).watchSingleOrNull();
  }

  Stream<List<LearningStageRow>> watchStagesForGoal(String goalId) {
    return (select(learningStagesTable)
          ..where((t) => t.learningGoalId.equals(goalId))
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .watch();
  }

  Stream<List<BookRow>> watchBooksForGoal(String goalId) {
    final query = select(booksTable).join([
      innerJoin(learningGoalBooksTable, learningGoalBooksTable.bookId.equalsExp(booksTable.id)),
    ])
      ..where(learningGoalBooksTable.learningGoalId.equals(goalId));
    return query.watch().map((rows) => rows.map((r) => r.readTable(booksTable)).toList());
  }

  Future<void> upsertGoal(LearningGoalsTableCompanion companion) {
    return into(learningGoalsTable).insertOnConflictUpdate(companion);
  }

  Future<int> nextStageOrder(String goalId) async {
    final rows = await (select(learningStagesTable)..where((t) => t.learningGoalId.equals(goalId))).get();
    return rows.length;
  }

  Future<void> insertStage(LearningStagesTableCompanion companion) {
    return into(learningStagesTable).insertOnConflictUpdate(companion);
  }

  Future<void> setStageCompleted(String stageId, bool completed) {
    return (update(learningStagesTable)..where((t) => t.id.equals(stageId)))
        .write(LearningStagesTableCompanion(completed: Value(completed)));
  }

  Future<void> deleteStage(String stageId) {
    return (delete(learningStagesTable)..where((t) => t.id.equals(stageId))).go();
  }

  Future<void> linkBook(String goalId, String bookId) {
    return into(learningGoalBooksTable)
        .insertOnConflictUpdate(LearningGoalBooksTableCompanion.insert(learningGoalId: goalId, bookId: bookId));
  }

  Future<void> unlinkBook(String goalId, String bookId) {
    return (delete(learningGoalBooksTable)
          ..where((t) => t.learningGoalId.equals(goalId) & t.bookId.equals(bookId)))
        .go();
  }

  Future<void> deleteGoal(String id) async {
    await transaction(() async {
      await (delete(learningStagesTable)..where((t) => t.learningGoalId.equals(id))).go();
      await (delete(learningGoalBooksTable)..where((t) => t.learningGoalId.equals(id))).go();
      await (delete(learningGoalResourcesTable)..where((t) => t.learningGoalId.equals(id))).go();
      await (delete(learningGoalsTable)..where((t) => t.id.equals(id))).go();
    });
  }
}
