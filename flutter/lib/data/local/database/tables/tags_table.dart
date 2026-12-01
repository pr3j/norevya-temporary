import 'package:drift/drift.dart';

@DataClassName('TagRow')
class TagsTable extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get kind => text().withDefault(const Constant('custom'))(); // genre | mood | custom

  @override
  Set<Column> get primaryKey => {id};
}
