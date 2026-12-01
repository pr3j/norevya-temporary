import 'package:drift/drift.dart';
import 'package:norevya/data/local/database/tables/books_table.dart';
import 'package:norevya/data/local/database/tables/resources_table.dart';

@DataClassName('BookResourceRow')
class BookResourcesTable extends Table {
  TextColumn get bookId => text().references(BooksTable, #id)();
  TextColumn get resourceId => text().references(ResourcesTable, #id)();

  @override
  Set<Column> get primaryKey => {bookId, resourceId};
}
