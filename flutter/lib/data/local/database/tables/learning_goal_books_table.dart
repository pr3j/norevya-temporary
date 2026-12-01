import 'package:drift/drift.dart';
import 'package:norevya/data/local/database/tables/books_table.dart';
import 'package:norevya/data/local/database/tables/learning_goals_table.dart';

/// Not in the original entity list — added because the spec explicitly
/// requires "linked books already owned" on a learning goal, and there
/// was no join table to express that relationship.
@DataClassName('LearningGoalBookRow')
class LearningGoalBooksTable extends Table {
  TextColumn get learningGoalId => text().references(LearningGoalsTable, #id)();
  TextColumn get bookId => text().references(BooksTable, #id)();

  @override
  Set<Column> get primaryKey => {learningGoalId, bookId};
}
