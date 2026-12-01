import 'package:drift/drift.dart';

@DataClassName('AuthorRow')
class AuthorsTable extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get sortName => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
