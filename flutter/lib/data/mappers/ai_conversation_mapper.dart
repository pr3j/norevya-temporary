import 'package:norevya/data/local/database/norevya_database.dart';
import 'package:norevya/domain/entities/ai_conversation.dart';
import 'package:norevya/domain/entities/ai_message.dart';

AiConversation aiConversationFromRow(AiConversationRow row) {
  return AiConversation(id: row.id, title: row.title, createdAt: row.createdAt, updatedAt: row.updatedAt);
}

AiMessage aiMessageFromRow(AiMessageRow row) {
  return AiMessage(
    id: row.id,
    conversationId: row.conversationId,
    role: AiMessageRole.values.byName(row.role),
    content: row.content,
    contextSummary: row.contextSummary,
    createdAt: row.createdAt,
  );
}
