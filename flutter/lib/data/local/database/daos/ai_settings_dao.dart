import 'package:drift/drift.dart';
import 'package:norevya/data/local/database/norevya_database.dart';
import 'package:norevya/data/local/database/tables/ai_settings_table.dart';

part 'ai_settings_dao.g.dart';

const kDefaultAiSettingsId = 'default';

@DriftAccessor(tables: [AiSettingsTable])
class AiSettingsDao extends DatabaseAccessor<NorevyaDatabase> with _$AiSettingsDaoMixin {
  AiSettingsDao(super.db);

  Stream<AiSettingsRow> watchSettings() {
    return (select(aiSettingsTable)..where((t) => t.id.equals(kDefaultAiSettingsId)))
        .watchSingleOrNull()
        .asyncMap((row) => row ?? _createDefaultRow());
  }

  Future<AiSettingsRow> _createDefaultRow() async {
    final now = DateTime.now();
    await into(aiSettingsTable).insertOnConflictUpdate(
      AiSettingsTableCompanion.insert(id: kDefaultAiSettingsId, updatedAt: now),
    );
    return (select(aiSettingsTable)..where((t) => t.id.equals(kDefaultAiSettingsId))).getSingle();
  }

  Future<void> upsert(AiSettingsTableCompanion companion) {
    return into(aiSettingsTable).insertOnConflictUpdate(companion);
  }

  Future<void> incrementRequestCount() async {
    final current = await (select(aiSettingsTable)..where((t) => t.id.equals(kDefaultAiSettingsId))).getSingle();
    await (update(aiSettingsTable)..where((t) => t.id.equals(kDefaultAiSettingsId)))
        .write(AiSettingsTableCompanion(requestCount: Value(current.requestCount + 1)));
  }
}
