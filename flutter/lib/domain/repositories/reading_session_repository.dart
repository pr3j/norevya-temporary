import 'package:norevya/core/result/result.dart';
import 'package:norevya/domain/entities/mood.dart';
import 'package:norevya/domain/entities/reading_session.dart';

abstract interface class ReadingSessionRepository {
  Stream<List<ReadingSession>> watchForBook(String bookId);
  Future<ReadingSession?> activeSessionForBook(String bookId);
  Future<Result<String>> startSession(String bookId);
  Future<Result<void>> finishSession({
    required String sessionId,
    ReadingMood? moodBefore,
    ReadingMood? moodAfter,
    int? pagesRead,
    String? note,
    int? focusLevel,
  });
  Future<Result<void>> deleteSession(String id);
}
