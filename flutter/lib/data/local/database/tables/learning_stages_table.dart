import 'package:drift/drift.dart';
import 'package:norevya/data/local/database/tables/learning_goals_table.dart';

@DataClassName('LearningStageRow')
class LearningStagesTable extends Table {
  TextColumn get id => text()();
  TextColumn get learningGoalId => text().references(LearningGoalsTable, #id)();
  IntColumn get sortOrder => integer()();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  BoolColumn get completed => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}
