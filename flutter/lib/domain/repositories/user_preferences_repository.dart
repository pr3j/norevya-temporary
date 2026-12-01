import 'package:norevya/core/result/result.dart';
import 'package:norevya/domain/entities/user_preferences.dart';

abstract interface class UserPreferencesRepository {
  Stream<UserPreferences> watch();
  Future<Result<void>> update(UserPreferences preferences);
}
