import 'package:drift/drift.dart';
import 'package:norevya/data/local/database/tables/books_table.dart';

@DataClassName('ReadingSessionRow')
class ReadingSessionsTable extends Table {
  TextColumn get id => text()();
  TextColumn get bookId => text().references(BooksTable, #id)();
  DateTimeColumn get startTime => dateTime()();
  DateTimeColumn get endTime => dateTime().nullable()();
  IntColumn get durationMinutes => integer().nullable()();
  IntColumn get pagesRead => integer().nullable()();
  TextColumn get moodBefore => text().nullable()();
  TextColumn get moodAfter => text().nullable()();
  IntColumn get focusLevel => integer().nullable()();
  TextColumn get note => text().nullable()();
  TextColumn get quoteReference => text().nullable()();
  IntColumn get pageReference => integer().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
