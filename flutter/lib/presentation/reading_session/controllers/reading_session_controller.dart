import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:norevya/domain/entities/mood.dart';
import 'package:norevya/domain/entities/reading_session.dart';
import 'package:norevya/providers/repository_providers.dart';

part 'reading_session_controller.g.dart';

@riverpod
class ReadingSessionController extends _$ReadingSessionController {
  @override
  FutureOr<void> build() {}

  /// Resumes the book's already-active session if one exists, otherwise
  /// starts a new one. Returns null on failure (state carries the error).
  Future<ReadingSession?> startOrResume(String bookId) async {
    state = const AsyncLoading();
    final repo = ref.read(readingSessionRepositoryProvider);
    final existing = await repo.activeSessionForBook(bookId);
    if (existing != null) {
      state = const AsyncData(null);
      return existing;
    }
    final result = await repo.startSession(bookId);
    return result.when(
      success: (id) {
        state = const AsyncData(null);
        final now = DateTime.now();
        return ReadingSession(id: id, bookId: bookId, startTime: now, createdAt: now);
      },
      failure: (f) {
        state = AsyncError(f, StackTrace.current);
        return null;
      },
    );
  }

  Future<bool> finish({
    required String sessionId,
    ReadingMood? moodBefore,
    ReadingMood? moodAfter,
    int? pagesRead,
    String? note,
    int? focusLevel,
  }) async {
    state = const AsyncLoading();
    final result = await ref.read(readingSessionRepositoryProvider).finishSession(
          sessionId: sessionId,
          moodBefore: moodBefore,
          moodAfter: moodAfter,
          pagesRead: pagesRead,
          note: note,
          focusLevel: focusLevel,
        );
    return result.when(
      success: (_) {
        state = const AsyncData(null);
        return true;
      },
      failure: (f) {
        state = AsyncError(f, StackTrace.current);
        return false;
      },
    );
  }
}
