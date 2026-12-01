import 'package:norevya/core/result/result.dart';
import 'package:norevya/domain/entities/ai_conversation.dart';
import 'package:norevya/domain/entities/ai_message.dart';

abstract interface class AiConversationRepository {
  Stream<List<AiConversation>> watchConversations();
  Stream<List<AiMessage>> watchMessages(String conversationId);

  /// Finds the most recent conversation or creates one — Norevya keeps a
  /// single ongoing AI thread rather than a conversation list, matching
  /// the MVP screen list (there's no separate "conversation history"
  /// screen required, only "clear chat history").
  Future<String> ensureConversation();

  /// [contextBlock] is what actually gets sent to the provider ahead of
  /// [userText]; [contextSummary] is the human-readable note stored
  /// alongside the message for transparency. The stored user message
  /// itself keeps [userText] clean, undecorated by the context block.
  Future<Result<AiMessage>> sendMessage({
    required String conversationId,
    required String userText,
    required String contextBlock,
    required String contextSummary,
  });

  Future<Result<void>> clearHistory();
}
