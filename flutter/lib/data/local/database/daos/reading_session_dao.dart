import 'package:drift/drift.dart';
import 'package:norevya/data/local/database/norevya_database.dart';
import 'package:norevya/data/local/database/tables/reading_sessions_table.dart';
import 'package:uuid/uuid.dart';

part 'reading_session_dao.g.dart';

@DriftAccessor(tables: [ReadingSessionsTable])
class ReadingSessionDao extends DatabaseAccessor<NorevyaDatabase> with _$ReadingSessionDaoMixin {
  ReadingSessionDao(super.db);

  Stream<List<ReadingSessionRow>> watchSessionsForBook(String bookId) {
    return (select(readingSessionsTable)
          ..where((t) => t.bookId.equals(bookId))
          ..orderBy([(t) => OrderingTerm.desc(t.startTime)]))
        .watch();
  }

  Future<ReadingSessionRow?> getActiveSessionForBook(String bookId) {
    return (select(readingSessionsTable)..where((t) => t.bookId.equals(bookId) & t.endTime.isNull()))
        .getSingleOrNull();
  }

  Future<ReadingSessionRow> getSession(String id) {
    return (select(readingSessionsTable)..where((t) => t.id.equals(id))).getSingle();
  }

  Future<String> createSession(String bookId) async {
    final id = const Uuid().v4();
    final now = DateTime.now();
    await into(readingSessionsTable).insertOnConflictUpdate(
      ReadingSessionsTableCompanion.insert(id: id, bookId: bookId, startTime: now, createdAt: now),
    );
    return id;
  }

  /// Used only by data import — a bulk insert with arbitrary historical
  /// timestamps, bypassing the "start now" semantics of createSession.
  Future<void> insertHistoricalSession(ReadingSessionsTableCompanion companion) {
    return into(readingSessionsTable).insertOnConflictUpdate(companion);
  }

  Future<void> finishSession(
    String id, {
    required DateTime endTime,
    required int durationMinutes,
    int? pagesRead,
    String? moodBefore,
    String? moodAfter,
    String? note,
    int? focusLevel,
  }) async {
    await (update(readingSessionsTable)..where((t) => t.id.equals(id))).write(
      ReadingSessionsTableCompanion(
        endTime: Value(endTime),
        durationMinutes: Value(durationMinutes),
        pagesRead: Value(pagesRead),
        moodBefore: Value(moodBefore),
        moodAfter: Value(moodAfter),
        note: Value(note),
        focusLevel: Value(focusLevel),
      ),
    );
  }

  Future<void> deleteSession(String id) {
    return (delete(readingSessionsTable)..where((t) => t.id.equals(id))).go();
  }
}
