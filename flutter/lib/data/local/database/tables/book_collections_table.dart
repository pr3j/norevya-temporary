import 'package:drift/drift.dart';
import 'package:norevya/data/local/database/tables/books_table.dart';
import 'package:norevya/data/local/database/tables/collections_table.dart';

@DataClassName('BookCollectionRow')
class BookCollectionsTable extends Table {
  TextColumn get bookId => text().references(BooksTable, #id)();
  TextColumn get collectionId => text().references(CollectionsTable, #id)();

  @override
  Set<Column> get primaryKey => {bookId, collectionId};
}
