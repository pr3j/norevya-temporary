import 'package:norevya/core/errors/failure.dart';
import 'package:norevya/core/result/result.dart';
import 'package:norevya/data/local/database/daos/reading_session_dao.dart';
import 'package:norevya/data/mappers/reading_session_mapper.dart';
import 'package:norevya/domain/entities/book.dart';
import 'package:norevya/domain/entities/mood.dart';
import 'package:norevya/domain/entities/reading_session.dart';
import 'package:norevya/domain/repositories/book_repository.dart';
import 'package:norevya/domain/repositories/reading_session_repository.dart';

class ReadingSessionRepositoryImpl implements ReadingSessionRepository {
  ReadingSessionRepositoryImpl(this._dao, this._bookRepository);
  final ReadingSessionDao _dao;
  final BookRepository _bookRepository;

  @override
  Stream<List<ReadingSession>> watchForBook(String bookId) {
    return _dao.watchSessionsForBook(bookId).map((rows) => rows.map(readingSessionFromRow).toList());
  }

  @override
  Future<ReadingSession?> activeSessionForBook(String bookId) async {
    final row = await _dao.getActiveSessionForBook(bookId);
    return row == null ? null : readingSessionFromRow(row);
  }

  @override
  Future<Result<String>> startSession(String bookId) async {
    try {
      final id = await _dao.createSession(bookId);
      final book = await _bookRepository.getById(bookId);
      if (book != null) {
        final nextStatus = switch (book.status) {
          BookStatus.finished => BookStatus.rereading,
          BookStatus.reading || BookStatus.rereading => book.status,
          _ => BookStatus.reading,
        };
        await _bookRepository.updateBook(
          book.copyWith(status: nextStatus, lastOpenedDate: DateTime.now()),
        );
      }
      return Success(id);
    } catch (e) {
      return ResultError(DatabaseFailure('Could not start a reading session', cause: e));
    }
  }

  @override
  Future<Result<void>> finishSession({
    required String sessionId,
    ReadingMood? moodBefore,
    ReadingMood? moodAfter,
    int? pagesRead,
    String? note,
    int? focusLevel,
  }) async {
    try {
      final row = await _dao.getSession(sessionId);
      final now = DateTime.now();
      final duration = now.difference(row.startTime).inMinutes;
      await _dao.finishSession(
        sessionId,
        endTime: now,
        durationMinutes: duration < 0 ? 0 : duration,
        pagesRead: pagesRead,
        moodBefore: moodBefore?.name,
        moodAfter: moodAfter?.name,
        note: note,
        focusLevel: focusLevel,
      );

      if (pagesRead != null) {
        final book = await _bookRepository.getById(row.bookId);
        if (book != null) {
          final progress = (book.pageCount != null && book.pageCount! > 0)
              ? (pagesRead / book.pageCount!).clamp(0.0, 1.0)
              : book.progressPercent;
          await _bookRepository.updateBook(
            book.copyWith(currentPage: pagesRead, progressPercent: progress, lastOpenedDate: now),
          );
        }
      }
      return const Success(null);
    } catch (e) {
      return ResultError(DatabaseFailure('Could not finish this session', cause: e));
    }
  }

  @override
  Future<Result<void>> deleteSession(String id) async {
    try {
      await _dao.deleteSession(id);
      return const Success(null);
    } catch (e) {
      return ResultError(DatabaseFailure('Could not delete this session', cause: e));
    }
  }
}
