import 'package:drift/drift.dart' show Value;
import 'package:norevya/data/local/database/daos/ai_settings_dao.dart' show kDefaultAiSettingsId;
import 'package:norevya/data/local/database/norevya_database.dart';
import 'package:norevya/data/local/database/tables/ai_settings_table.dart';
import 'package:norevya/domain/entities/ai_settings.dart';

AiSettings aiSettingsFromRow(AiSettingsRow row) {
  return AiSettings(
    provider: AiProviderType.values.byName(row.provider),
    model: row.model,
    baseUrl: row.baseUrl,
    temperature: row.temperature,
    maxTokens: row.maxTokens,
    timeoutSeconds: row.timeoutSeconds,
    sendBookMetadata: row.sendBookMetadata,
    sendNotes: row.sendNotes,
    sendReadingHistory: row.sendReadingHistory,
    sendLearningGoals: row.sendLearningGoals,
    askBeforeEveryRequest: row.askBeforeEveryRequest,
    requestCount: row.requestCount,
    updatedAt: row.updatedAt,
  );
}

AiSettingsTableCompanion aiSettingsToCompanion(AiSettings settings) {
  return AiSettingsTableCompanion(
    id: const Value(kDefaultAiSettingsId),
    provider: Value(settings.provider.name),
    model: Value(settings.model),
    baseUrl: Value(settings.baseUrl),
    temperature: Value(settings.temperature),
    maxTokens: Value(settings.maxTokens),
    timeoutSeconds: Value(settings.timeoutSeconds),
    sendBookMetadata: Value(settings.sendBookMetadata),
    sendNotes: Value(settings.sendNotes),
    sendReadingHistory: Value(settings.sendReadingHistory),
    sendLearningGoals: Value(settings.sendLearningGoals),
    askBeforeEveryRequest: Value(settings.askBeforeEveryRequest),
    requestCount: Value(settings.requestCount),
    updatedAt: Value(DateTime.now()),
  );
}
