import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:norevya/domain/entities/ai_settings.dart';
import 'package:norevya/domain/entities/book.dart';
import 'package:norevya/domain/entities/learning_goal.dart';
import 'package:norevya/providers/repository_providers.dart';

part 'ai_chat_controller.g.dart';

@riverpod
class AiChatController extends _$AiChatController {
  @override
  FutureOr<void> build() {}

  /// Builds exactly what will be sent: [block] is the literal text
  /// prepended to the API call, [summary] is the human-readable
  /// description shown to the user before they confirm sending, and it
  /// explicitly names anything excluded by the current settings.
  Future<({String block, String summary})> buildContext({
    required List<Book> selectedBooks,
    required LearningGoal? selectedGoal,
    required AiSettings settings,
  }) async {
    final lines = <String>[];
    final included = <String>[];
    final excluded = <String>[];

    if (selectedBooks.isNotEmpty) {
      included.add('${selectedBooks.length} book${selectedBooks.length == 1 ? '' : 's'}');
      if (!settings.sendBookMetadata) excluded.add('book details excluded');
      if (!settings.sendNotes) excluded.add('notes excluded');
      if (!settings.sendReadingHistory) excluded.add('reading history excluded');

      for (final book in selectedBooks) {
        if (settings.sendBookMetadata) {
          final authors = book.authors.isNotEmpty ? ' by ${book.authors.join(', ')}' : '';
          final description = book.description != null ? ' — ${book.description}' : '';
          lines.add('Book: "${book.title}"$authors$description');
        }
        if (settings.sendNotes && book.notes != null && book.notes!.trim().isNotEmpty) {
          lines.add('Notes on "${book.title}": ${book.notes}');
        }
        if (settings.sendReadingHistory) {
          final sessions = await ref.read(readingSessionRepositoryProvider).watchForBook(book.id).first;
          if (sessions.isNotEmpty) {
            final lastDate = sessions.first.startTime.toLocal().toString().split(' ').first;
            lines.add('Reading history for "${book.title}": ${sessions.length} session(s), last on $lastDate.');
          }
        }
      }
    }

    if (selectedGoal != null) {
      included.add('1 learning goal');
      if (!settings.sendLearningGoals) {
        excluded.add('learning goal details excluded');
      } else {
        final description = selectedGoal.description != null ? ' — ${selectedGoal.description}' : '';
        lines.add('Learning goal: "${selectedGoal.title}"$description');
      }
    }

    final summaryParts = <String>[
      if (included.isNotEmpty) included.join(', ') else 'no extra context',
      if (excluded.isNotEmpty) excluded.join(', '),
    ];

    return (block: lines.join('\n'), summary: summaryParts.join('. '));
  }

  Future<bool> sendMessage({
    required String text,
    required List<Book> selectedBooks,
    required LearningGoal? selectedGoal,
  }) async {
    state = const AsyncLoading();
    try {
      final conversationId = await ref.read(aiConversationRepositoryProvider).ensureConversation();
      final settings = await ref.read(aiSettingsRepositoryProvider).watch().first;
      final context = await buildContext(selectedBooks: selectedBooks, selectedGoal: selectedGoal, settings: settings);

      final result = await ref.read(aiConversationRepositoryProvider).sendMessage(
            conversationId: conversationId,
            userText: text,
            contextBlock: context.block,
            contextSummary: (selectedBooks.isEmpty && selectedGoal == null) ? '' : context.summary,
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
    } catch (e, st) {
      state = AsyncError(e, st);
      return false;
    }
  }
}
