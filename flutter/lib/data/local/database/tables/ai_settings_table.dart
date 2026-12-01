import 'package:drift/drift.dart';

/// Deliberately has no column for the API key — see SecureKeyStore.
/// `sendBookMetadata`/`sendNotes`/`sendReadingHistory`/`sendLearningGoals`
/// all default false: opt-in, per the privacy-by-default principle.
@DataClassName('AiSettingsRow')
class AiSettingsTable extends Table {
  TextColumn get id => text()();
  TextColumn get provider => text().withDefault(const Constant('openAiCompatible'))();
  TextColumn get model => text().withDefault(const Constant('gpt-4o-mini'))();
  TextColumn get baseUrl => text().nullable()();
  RealColumn get temperature => real().withDefault(const Constant(0.7))();
  IntColumn get maxTokens => integer().withDefault(const Constant(800))();
  IntColumn get timeoutSeconds => integer().withDefault(const Constant(30))();
  BoolColumn get sendBookMetadata => boolean().withDefault(const Constant(false))();
  BoolColumn get sendNotes => boolean().withDefault(const Constant(false))();
  BoolColumn get sendReadingHistory => boolean().withDefault(const Constant(false))();
  BoolColumn get sendLearningGoals => boolean().withDefault(const Constant(false))();
  BoolColumn get askBeforeEveryRequest => boolean().withDefault(const Constant(true))();
  IntColumn get requestCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
