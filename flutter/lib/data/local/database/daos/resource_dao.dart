import 'package:drift/drift.dart';
import 'package:norevya/data/local/database/norevya_database.dart';
import 'package:norevya/data/local/database/tables/book_resources_table.dart';
import 'package:norevya/data/local/database/tables/learning_goal_resources_table.dart';
import 'package:norevya/data/local/database/tables/resources_table.dart';
import 'package:uuid/uuid.dart';

part 'resource_dao.g.dart';

@DriftAccessor(tables: [ResourcesTable, LearningGoalResourcesTable, BookResourcesTable])
class ResourceDao extends DatabaseAccessor<NorevyaDatabase> with _$ResourceDaoMixin {
  ResourceDao(super.db);

  Stream<List<ResourceRow>> watchResourcesForGoal(String goalId) {
    final query = select(resourcesTable).join([
      innerJoin(learningGoalResourcesTable, learningGoalResourcesTable.resourceId.equalsExp(resourcesTable.id)),
    ])
      ..where(learningGoalResourcesTable.learningGoalId.equals(goalId))
      ..orderBy([OrderingTerm.desc(resourcesTable.dateSaved)]);
    return query.watch().map((rows) => rows.map((r) => r.readTable(resourcesTable)).toList());
  }

  Future<String> createResource({
    required String title,
    required String url,
    required String type,
    String? description,
    String? creator,
    String? learningGoalId,
    String? bookId,
  }) async {
    final id = const Uuid().v4();
    await into(resourcesTable).insertOnConflictUpdate(
      ResourcesTableCompanion.insert(
        id: id,
        title: title,
        url: url,
        type: Value(type),
        description: Value(description),
        creator: Value(creator),
        dateSaved: DateTime.now(),
      ),
    );
    if (learningGoalId != null) {
      await into(learningGoalResourcesTable).insertOnConflictUpdate(
        LearningGoalResourcesTableCompanion.insert(learningGoalId: learningGoalId, resourceId: id),
      );
    }
    if (bookId != null) {
      await into(bookResourcesTable).insertOnConflictUpdate(
        BookResourcesTableCompanion.insert(bookId: bookId, resourceId: id),
      );
    }
    return id;
  }

  Future<void> setCompleted(String resourceId, bool completed) {
    return (update(resourcesTable)..where((t) => t.id.equals(resourceId)))
        .write(ResourcesTableCompanion(completed: Value(completed)));
  }

  Future<void> deleteResource(String id) async {
    await transaction(() async {
      await (delete(learningGoalResourcesTable)..where((t) => t.resourceId.equals(id))).go();
      await (delete(bookResourcesTable)..where((t) => t.resourceId.equals(id))).go();
      await (delete(resourcesTable)..where((t) => t.id.equals(id))).go();
    });
  }
}
