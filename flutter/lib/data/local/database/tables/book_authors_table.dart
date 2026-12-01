import 'package:drift/drift.dart';
import 'package:norevya/data/local/database/tables/authors_table.dart';
import 'package:norevya/data/local/database/tables/books_table.dart';

@DataClassName('BookAuthorRow')
class BookAuthorsTable extends Table {
  TextColumn get bookId => text().references(BooksTable, #id)();
  TextColumn get authorId => text().references(AuthorsTable, #id)();
  TextColumn get role => text().withDefault(const Constant('author'))(); // author | translator

  @override
  Set<Column> get primaryKey => {bookId, authorId};
}
