import 'package:norevya/core/errors/failure.dart';
import 'package:norevya/core/result/result.dart';
import 'package:norevya/data/local/database/daos/user_preferences_dao.dart';
import 'package:norevya/data/mappers/user_preferences_mapper.dart';
import 'package:norevya/domain/entities/user_preferences.dart';
import 'package:norevya/domain/repositories/user_preferences_repository.dart';

class UserPreferencesRepositoryImpl implements UserPreferencesRepository {
  UserPreferencesRepositoryImpl(this._dao);
  final UserPreferencesDao _dao;

  @override
  Stream<UserPreferences> watch() => _dao.watchPreferences().map(userPreferencesFromRow);

  @override
  Future<Result<void>> update(UserPreferences preferences) async {
    try {
      await _dao.upsert(userPreferencesToCompanion(preferences));
      return const Success(null);
    } catch (e) {
      return ResultError(DatabaseFailure('Could not save preferences', cause: e));
    }
  }
}
