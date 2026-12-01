import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:norevya/domain/entities/mood.dart';

part 'reading_session.freezed.dart';

@freezed
class ReadingSession with _$ReadingSession {
  const factory ReadingSession({
    required String id,
    required String bookId,
    required DateTime startTime,
    DateTime? endTime,
    int? durationMinutes,
    int? pagesRead,
    ReadingMood? moodBefore,
    ReadingMood? moodAfter,
    int? focusLevel,
    String? note,
    String? quoteReference,
    int? pageReference,
    required DateTime createdAt,
  }) = _ReadingSession;
}
