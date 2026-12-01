import 'package:drift/drift.dart';
import 'package:norevya/data/local/database/tables/learning_goals_table.dart';
import 'package:norevya/data/local/database/tables/resources_table.dart';

@DataClassName('LearningGoalResourceRow')
class LearningGoalResourcesTable extends Table {
  TextColumn get learningGoalId => text().references(LearningGoalsTable, #id)();
  TextColumn get resourceId => text().references(ResourcesTable, #id)();

  @override
  Set<Column> get primaryKey => {learningGoalId, resourceId};
}
