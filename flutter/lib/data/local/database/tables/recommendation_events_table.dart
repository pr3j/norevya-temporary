import 'package:drift/drift.dart';
import 'package:norevya/data/local/database/tables/books_table.dart';

@DataClassName('RecommendationEventRow')
class RecommendationEventsTable extends Table {
  TextColumn get id => text()();
  TextColumn get bookId => text().references(BooksTable, #id)();
  DateTimeColumn get timestamp => dateTime()();
  TextColumn get criteriaSnapshot => text()();
  TextColumn get confidenceLabel => text()();

  @override
  Set<Column> get primaryKey => {id};
}
