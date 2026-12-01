import 'package:drift/drift.dart';
import 'package:norevya/data/local/database/norevya_database.dart';
import 'package:norevya/data/local/database/tables/user_preferences_table.dart';

part 'user_preferences_dao.g.dart';

const kDefaultPreferencesId = 'default';

@DriftAccessor(tables: [UserPreferencesTable])
class UserPreferencesDao extends DatabaseAccessor<NorevyaDatabase> with _$UserPreferencesDaoMixin {
  UserPreferencesDao(super.db);

  Stream<UserPreferencesRow> watchPreferences() {
    return (select(userPreferencesTable)..where((t) => t.id.equals(kDefaultPreferencesId)))
        .watchSingleOrNull()
        .asyncMap((row) => row ?? _createDefaultRow());
  }

  Future<UserPreferencesRow> _createDefaultRow() async {
    final now = DateTime.now();
    await into(userPreferencesTable).insertOnConflictUpdate(
      UserPreferencesTableCompanion.insert(id: kDefaultPreferencesId, createdAt: now, updatedAt: now),
    );
    return (select(userPreferencesTable)..where((t) => t.id.equals(kDefaultPreferencesId))).getSingle();
  }

  Future<void> upsert(UserPreferencesTableCompanion companion) {
    return into(userPreferencesTable).insertOnConflictUpdate(companion);
  }
}
