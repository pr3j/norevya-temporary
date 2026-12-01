import 'package:norevya/core/result/result.dart';
import 'package:norevya/domain/entities/ai_settings.dart';

abstract interface class AiSettingsRepository {
  Stream<AiSettings> watch();
  Future<bool> hasStoredKey();
  Future<Result<void>> update(AiSettings settings);
  Future<Result<void>> saveApiKey(String key);
  Future<Result<void>> deleteApiKey();

  /// Never exposes the key itself — only whether the round trip succeeded.
  Future<bool> testConnection();
  Future<void> recordRequest();
}
