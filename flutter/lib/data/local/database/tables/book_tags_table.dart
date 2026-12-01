import 'package:drift/drift.dart';
import 'package:norevya/data/local/database/tables/books_table.dart';
import 'package:norevya/data/local/database/tables/tags_table.dart';

@DataClassName('BookTagRow')
class BookTagsTable extends Table {
  TextColumn get bookId => text().references(BooksTable, #id)();
  TextColumn get tagId => text().references(TagsTable, #id)();

  @override
  Set<Column> get primaryKey => {bookId, tagId};
}
