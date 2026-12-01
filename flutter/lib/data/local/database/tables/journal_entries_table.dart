import 'package:drift/drift.dart';
import 'package:norevya/data/local/database/tables/books_table.dart';

@DataClassName('JournalEntryRow')
class JournalEntriesTable extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get body => text()();
  TextColumn get bookId => text().nullable().references(BooksTable, #id)();
  IntColumn get pageNumber => integer().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
