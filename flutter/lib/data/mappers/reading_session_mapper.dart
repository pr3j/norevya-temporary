import 'package:norevya/data/local/database/norevya_database.dart';
import 'package:norevya/domain/entities/mood.dart';
import 'package:norevya/domain/entities/reading_session.dart';

ReadingSession readingSessionFromRow(ReadingSessionRow row) {
  return ReadingSession(
    id: row.id,
    bookId: row.bookId,
    startTime: row.startTime,
    endTime: row.endTime,
    durationMinutes: row.durationMinutes,
    pagesRead: row.pagesRead,
    moodBefore: row.moodBefore == null ? null : ReadingMood.values.byName(row.moodBefore!),
    moodAfter: row.moodAfter == null ? null : ReadingMood.values.byName(row.moodAfter!),
    focusLevel: row.focusLevel,
    note: row.note,
    quoteReference: row.quoteReference,
    pageReference: row.pageReference,
    createdAt: row.createdAt,
  );
}
