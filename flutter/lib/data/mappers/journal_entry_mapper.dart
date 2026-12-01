import 'package:drift/drift.dart' show Value;
import 'package:norevya/data/local/database/tables/journal_entries_table.dart';
import 'package:norevya/domain/entities/journal_entry.dart';

JournalEntry journalEntryFromRow(JournalEntryRow row) {
  return JournalEntry(
    id: row.id,
    title: row.title,
    body: row.body,
    bookId: row.bookId,
    pageNumber: row.pageNumber,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  );
}

JournalEntriesTableCompanion journalEntryToCompanion(JournalEntry entry) {
  return JournalEntriesTableCompanion(
    id: Value(entry.id),
    title: Value(entry.title),
    body: Value(entry.body),
    bookId: Value(entry.bookId),
    pageNumber: Value(entry.pageNumber),
    createdAt: Value(entry.createdAt),
    updatedAt: Value(DateTime.now()),
  );
}
