import 'package:freezed_annotation/freezed_annotation.dart';

part 'ai_conversation.freezed.dart';

@freezed
class AiConversation with _$AiConversation {
  const factory AiConversation({
    required String id,
    required String title,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _AiConversation;
}
