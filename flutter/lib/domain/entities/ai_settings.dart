import 'package:freezed_annotation/freezed_annotation.dart';

part 'ai_settings.freezed.dart';

enum AiProviderType { openAiCompatible }

extension AiProviderTypeLabel on AiProviderType {
  String get label => switch (this) {
        AiProviderType.openAiCompatible => 'OpenAI-compatible',
      };
}

/// Never carries the API key — that lives only in secure storage
/// (see SecureKeyStore), never in this entity or the database.
@freezed
class AiSettings with _$AiSettings {
  const factory AiSettings({
    @Default(AiProviderType.openAiCompatible) AiProviderType provider,
    @Default('gpt-4o-mini') String model,
    String? baseUrl,
    @Default(0.7) double temperature,
    @Default(800) int maxTokens,
    @Default(30) int timeoutSeconds,
    @Default(false) bool sendBookMetadata,
    @Default(false) bool sendNotes,
    @Default(false) bool sendReadingHistory,
    @Default(false) bool sendLearningGoals,
    @Default(true) bool askBeforeEveryRequest,
    @Default(0) int requestCount,
    required DateTime updatedAt,
  }) = _AiSettings;
}
