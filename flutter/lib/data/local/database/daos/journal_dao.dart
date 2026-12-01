import 'package:drift/drift.dart';
import 'package:norevya/data/local/database/norevya_database.dart';
import 'package:norevya/data/local/database/tables/journal_entries_table.dart';

part 'journal_dao.g.dart';

@DriftAccessor(tables: [JournalEntriesTable])
class JournalDao extends DatabaseAccessor<NorevyaDatabase> with _$JournalDaoMixin {
  JournalDao(super.db);

  Stream<List<JournalEntryRow>> watchAllEntries() {
    return (select(journalEntriesTable)..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).watch();
  }

  Stream<JournalEntryRow?> watchEntry(String id) {
    return (select(journalEntriesTable)..where((t) => t.id.equals(id))).watchSingleOrNull();
  }

  Future<void> upsertEntry(JournalEntriesTableCompanion companion) {
    return into(journalEntriesTable).insertOnConflictUpdate(companion);
  }

  Future<void> deleteEntry(String id) {
    return (delete(journalEntriesTable)..where((t) => t.id.equals(id))).go();
  }
}
