import 'package:drift/drift.dart';

@DataClassName('LearningGoalRow')
class LearningGoalsTable extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get description => text().nullable()();
  TextColumn get currentLevel => text().nullable()();
  TextColumn get desiredOutcome => text().nullable()();
  IntColumn get weeklyMinutesAvailable => integer().nullable()();
  TextColumn get nextAction => text().nullable()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get targetDate => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
