import 'package:norevya/core/result/result.dart';
import 'package:norevya/domain/entities/journal_entry.dart';

abstract interface class JournalRepository {
  Stream<List<JournalEntry>> watchAll();
  Stream<JournalEntry?> watchById(String id);
  Future<Result<void>> save(JournalEntry entry);
  Future<Result<void>> delete(String id);
}
