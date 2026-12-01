import 'package:freezed_annotation/freezed_annotation.dart';

part 'ai_message.freezed.dart';

enum AiMessageRole { user, assistant, system }

@freezed
class AiMessage with _$AiMessage {
  const factory AiMessage({
    required String id,
    required String conversationId,
    required AiMessageRole role,
    required String content,
    /// Human-readable record of what context was attached when this
    /// message was sent — shown under the bubble for transparency.
    String? contextSummary,
    required DateTime createdAt,
  }) = _AiMessage;
}
