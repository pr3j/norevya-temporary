import 'package:drift/drift.dart';
import 'package:norevya/data/local/database/tables/ai_conversations_table.dart';

@DataClassName('AiMessageRow')
class AiMessagesTable extends Table {
  TextColumn get id => text()();
  TextColumn get conversationId => text().references(AiConversationsTable, #id)();
  TextColumn get role => text()();
  TextColumn get content => text()();
  TextColumn get contextSummary => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
