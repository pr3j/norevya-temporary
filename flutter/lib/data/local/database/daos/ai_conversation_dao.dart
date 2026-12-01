import 'package:drift/drift.dart';
import 'package:norevya/data/local/database/norevya_database.dart';
import 'package:norevya/data/local/database/tables/ai_conversations_table.dart';
import 'package:norevya/data/local/database/tables/ai_messages_table.dart';

part 'ai_conversation_dao.g.dart';

@DriftAccessor(tables: [AiConversationsTable, AiMessagesTable])
class AiConversationDao extends DatabaseAccessor<NorevyaDatabase> with _$AiConversationDaoMixin {
  AiConversationDao(super.db);

  Stream<List<AiConversationRow>> watchAllConversations() {
    return (select(aiConversationsTable)..orderBy([(t) => OrderingTerm.desc(t.updatedAt)])).watch();
  }

  Future<List<AiConversationRow>> getAllConversationsOnce() {
    return (select(aiConversationsTable)..orderBy([(t) => OrderingTerm.desc(t.updatedAt)])).get();
  }

  Stream<List<AiMessageRow>> watchMessages(String conversationId) {
    return (select(aiMessagesTable)
          ..where((t) => t.conversationId.equals(conversationId))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .watch();
  }

  Future<List<AiMessageRow>> getMessagesOnce(String conversationId) {
    return (select(aiMessagesTable)
          ..where((t) => t.conversationId.equals(conversationId))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();
  }

  Future<void> upsertConversation(AiConversationsTableCompanion companion) {
    return into(aiConversationsTable).insertOnConflictUpdate(companion);
  }

  Future<void> insertMessage(AiMessagesTableCompanion companion) {
    return into(aiMessagesTable).insertOnConflictUpdate(companion);
  }

  Future<void> touchConversation(String id) {
    return (update(aiConversationsTable)..where((t) => t.id.equals(id)))
        .write(AiConversationsTableCompanion(updatedAt: Value(DateTime.now())));
  }

  Future<void> clearAllHistory() async {
    await transaction(() async {
      await delete(aiMessagesTable).go();
      await delete(aiConversationsTable).go();
    });
  }
}
