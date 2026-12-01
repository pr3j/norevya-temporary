import 'package:drift/drift.dart';

@DataClassName('UserPreferencesRow')
class UserPreferencesTable extends Table {
  TextColumn get id => text()();
  TextColumn get displayName => text().nullable()();
  TextColumn get preferredLanguage => text().withDefault(const Constant('en'))();

  // JSON-encoded List<String>; encoding/decoding is handled in the mapper
  // layer rather than a Drift TypeConverter, to keep persistence dumb.
  TextColumn get readingLanguages => text().nullable()();
  TextColumn get preferredGenres => text().nullable()();
  TextColumn get preferredFormats => text().nullable()();
  TextColumn get moodPreferences => text().nullable()();

  IntColumn get typicalSessionMinutes => integer().withDefault(const Constant(30))();
  TextColumn get difficultyPreference => text().withDefault(const Constant('any'))();
  RealColumn get recommendationDiversity => real().withDefault(const Constant(0.4))();
  IntColumn get booksPerRecommendationResult => integer().withDefault(const Constant(1))();
  TextColumn get timeZone => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
