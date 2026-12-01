import 'package:norevya/core/errors/failure.dart';
import 'package:norevya/core/result/result.dart';
import 'package:norevya/data/local/database/daos/ai_settings_dao.dart';
import 'package:norevya/data/local/secure/secure_key_store.dart';
import 'package:norevya/data/mappers/ai_settings_mapper.dart';
import 'package:norevya/domain/entities/ai_settings.dart';
import 'package:norevya/domain/repositories/ai_settings_repository.dart';
import 'package:norevya/services/ai/ai_provider.dart';

class AiSettingsRepositoryImpl implements AiSettingsRepository {
  AiSettingsRepositoryImpl(this._dao, this._keyStore, this._provider);
  final AiSettingsDao _dao;
  final SecureKeyStore _keyStore;
  final AiProvider _provider;

  @override
  Stream<AiSettings> watch() => _dao.watchSettings().map(aiSettingsFromRow);

  @override
  Future<bool> hasStoredKey() async => (await _keyStore.readKey()) != null;

  @override
  Future<Result<void>> update(AiSettings settings) async {
    try {
      await _dao.upsert(aiSettingsToCompanion(settings));
      return const Success(null);
    } catch (e) {
      return ResultError(DatabaseFailure('Could not save AI settings', cause: e));
    }
  }

  @override
  Future<Result<void>> saveApiKey(String key) async {
    try {
      await _keyStore.saveKey(key.trim());
      return const Success(null);
    } catch (e) {
      return ResultError(UnknownFailure('Could not securely store the API key', cause: e));
    }
  }

  @override
  Future<Result<void>> deleteApiKey() async {
    try {
      await _keyStore.deleteKey();
      return const Success(null);
    } catch (e) {
      return ResultError(UnknownFailure('Could not delete the API key', cause: e));
    }
  }

  @override
  Future<bool> testConnection() async {
    final key = await _keyStore.readKey();
    if (key == null) return false;
    final settings = await watch().first;
    return _provider.testConnection(apiKey: key, baseUrl: settings.baseUrl, model: settings.model);
  }

  @override
  Future<void> recordRequest() => _dao.incrementRequestCount();
}
