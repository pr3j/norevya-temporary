import 'package:drift/drift.dart';

@DataClassName('ResourceRow')
class ResourcesTable extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get url => text()();
  TextColumn get type => text().withDefault(const Constant('article'))();
  TextColumn get description => text().nullable()();
  TextColumn get creator => text().nullable()();
  TextColumn get sourceLabel => text().withDefault(const Constant('userAdded'))();
  BoolColumn get completed => boolean().withDefault(const Constant(false))();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get dateSaved => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
