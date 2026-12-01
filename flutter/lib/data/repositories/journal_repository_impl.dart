import 'package:norevya/core/errors/failure.dart';
import 'package:norevya/core/result/result.dart';
import 'package:norevya/data/local/database/daos/journal_dao.dart';
import 'package:norevya/data/mappers/journal_entry_mapper.dart';
import 'package:norevya/domain/entities/journal_entry.dart';
import 'package:norevya/domain/repositories/journal_repository.dart';

class JournalRepositoryImpl implements JournalRepository {
  JournalRepositoryImpl(this._dao);
  final JournalDao _dao;

  @override
  Stream<List<JournalEntry>> watchAll() {
    return _dao.watchAllEntries().map((rows) => rows.map(journalEntryFromRow).toList());
  }

  @override
  Stream<JournalEntry?> watchById(String id) {
    return _dao.watchEntry(id).map((row) => row == null ? null : journalEntryFromRow(row));
  }

  @override
  Future<Result<void>> save(JournalEntry entry) async {
    try {
      await _dao.upsertEntry(journalEntryToCompanion(entry));
      return const Success(null);
    } catch (e) {
      return ResultError(DatabaseFailure('Could not save this entry', cause: e));
    }
  }

  @override
  Future<Result<void>> delete(String id) async {
    try {
      await _dao.deleteEntry(id);
      return const Success(null);
    } catch (e) {
      return ResultError(DatabaseFailure('Could not delete this entry', cause: e));
    }
  }
}
