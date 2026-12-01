import 'package:drift/drift.dart';

@DataClassName('BookRow')
class BooksTable extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get subtitle => text().nullable()();
  TextColumn get isbn => text().nullable()();
  TextColumn get edition => text().nullable()();
  TextColumn get publisher => text().nullable()();
  IntColumn get publicationYear => integer().nullable()();
  IntColumn get pageCount => integer().nullable()();
  TextColumn get language => text().nullable()();
  TextColumn get coverPath => text().nullable()();
  TextColumn get description => text().nullable()();
  TextColumn get userSummary => text().nullable()();
  RealColumn get rating => real().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get difficulty => text().nullable()(); // BookDifficulty enum name
  IntColumn get estimatedReadingMinutes => integer().nullable()();
  TextColumn get location => text().nullable()();
  TextColumn get availabilityLink => text().nullable()();
  TextColumn get purchaseLink => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('wantToRead'))();
  TextColumn get format => text().withDefault(const Constant('physical'))();
  IntColumn get currentPage => integer().nullable()();
  RealColumn get progressPercent => real().nullable()();
  DateTimeColumn get dateAdded => dateTime()();
  DateTimeColumn get dateStarted => dateTime().nullable()();
  DateTimeColumn get dateFinished => dateTime().nullable()();
  DateTimeColumn get datePaused => dateTime().nullable()();
  DateTimeColumn get lastOpenedDate => dateTime().nullable()();
  BoolColumn get favorite => boolean().withDefault(const Constant(false))();
  BoolColumn get recommendationEligible => boolean().withDefault(const Constant(true))();
  BoolColumn get doNotRecommend => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
