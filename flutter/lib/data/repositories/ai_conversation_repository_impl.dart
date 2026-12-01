import 'package:drift/drift.dart' show Value;
import 'package:uuid/uuid.dart';
import 'package:norevya/core/errors/failure.dart';
import 'package:norevya/core/result/result.dart';
import 'package:norevya/data/local/database/daos/ai_conversation_dao.dart';
import 'package:norevya/data/local/database/tables/ai_conversations_table.dart';
import 'package:norevya/data/local/database/tables/ai_messages_table.dart';
import 'package:norevya/data/local/secure/secure_key_store.dart';
import 'package:norevya/data/mappers/ai_conversation_mapper.dart';
import 'package:norevya/domain/entities/ai_conversation.dart';
import 'package:norevya/domain/entities/ai_message.dart';
import 'package:norevya/domain/repositories/ai_conversation_repository.dart';
import 'package:norevya/domain/repositories/ai_settings_repository.dart';
import 'package:norevya/services/ai/ai_provider.dart';

class AiConversationRepositoryImpl implements AiConversationRepository {
  AiConversationRepositoryImpl(this._dao, this._keyStore, this._provider, this._settingsRepository);
  final AiConversationDao _dao;
  final SecureKeyStore _keyStore;
  final AiProvider _provider;
  final AiSettingsRepository _settingsRepository;

  static const _systemPrompt =
      'You are a calm, honest reading and learning assistant inside the Norevya app. '
      'Only reference books, notes, or context the user has explicitly shared in this '
      'conversation — never claim to have read a book, and never invent details, page '
      'numbers, or quotes that were not given to you. If asked something that needs '
      'medical, legal, or financial expertise, say so plainly rather than giving '
      'professional advice.';

  @override
  Stream<List<AiConversation>> watchConversations() {
    return _dao.watchAllConversations().map((rows) => rows.map(aiConversationFromRow).toList());
  }

  @override
  Stream<List<AiMessage>> watchMessages(String conversationId) {
    return _dao.watchMessages(conversationId).map((rows) => rows.map(aiMessageFromRow).toList());
  }

  @override
  Future<String> ensureConversation() async {
    final existing = await _dao.getAllConversationsOnce();
    if (existing.isNotEmpty) return existing.first.id;
    final id = const Uuid().v4();
    final now = DateTime.now();
    await _dao.upsertConversation(
      AiConversationsTableCompanion.insert(id: id, title: 'Chat', createdAt: now, updatedAt: now),
    );
    return id;
  }

  @override
  Future<Result<AiMessage>> sendMessage({
    required String conversationId,
    required String userText,
    required String contextBlock,
    required String contextSummary,
  }) async {
    final apiKey = await _keyStore.readKey();
    if (apiKey == null) {
      return const ResultError(ValidationFailure('No API key is stored. Add one in AI Settings first.'));
    }
    try {
      final settings = await _settingsRepository.watch().first;
      final priorMessages = await _dao.getMessagesOnce(conversationId);

      final now = DateTime.now();
      await _dao.insertMessage(
        AiMessagesTableCompanion.insert(
          id: const Uuid().v4(),
          conversationId: conversationId,
          role: 'user',
          content: userText,
          contextSummary: contextSummary.isEmpty ? const Value.absent() : Value(contextSummary),
          createdAt: now,
        ),
      );

      final messageForApi = contextBlock.isEmpty ? userText : '$contextBlock\n\n$userText';
      final turns = [
        for (final row in priorMessages) AiChatTurn(role: row.role, content: row.content),
        AiChatTurn(role: 'user', content: messageForApi),
      ];

      final response = await _provider.sendMessage(
        AiRequest(
          systemPrompt: _systemPrompt,
          messages: turns,
          model: settings.model,
          temperature: settings.temperature,
          maxTokens: settings.maxTokens,
          timeoutSeconds: settings.timeoutSeconds,
        ),
        apiKey: apiKey,
        baseUrl: settings.baseUrl,
      );

      final assistantId = const Uuid().v4();
      final assistantNow = DateTime.now();
      await _dao.insertMessage(
        AiMessagesTableCompanion.insert(
          id: assistantId,
          conversationId: conversationId,
          role: 'assistant',
          content: response.content,
          createdAt: assistantNow,
        ),
      );
      await _dao.touchConversation(conversationId);
      await _settingsRepository.recordRequest();

      return Success(
        AiMessage(
          id: assistantId,
          conversationId: conversationId,
          role: AiMessageRole.assistant,
          content: response.content,
          createdAt: assistantNow,
        ),
      );
    } on AiProviderException catch (e) {
      return ResultError(NetworkFailure(e.message, cause: e));
    } catch (e) {
      return ResultError(UnknownFailure('Something went wrong sending that message', cause: e));
    }
  }

  @override
  Future<Result<void>> clearHistory() async {
    try {
      await _dao.clearAllHistory();
      return const Success(null);
    } catch (e) {
      return ResultError(DatabaseFailure('Could not clear chat history', cause: e));
    }
  }
}
