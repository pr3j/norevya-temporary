import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:norevya/domain/entities/book.dart';
import 'package:norevya/domain/entities/learning_goal.dart';

part 'ai_chat_context_controller.freezed.dart';
part 'ai_chat_context_controller.g.dart';

/// Transient, per-message selection state — never persisted, always
/// cleared after a message is sent. The user has to consciously reattach
/// context for every message; nothing carries over silently.
@freezed
class AiChatContextSelection with _$AiChatContextSelection {
  const factory AiChatContextSelection({
    @Default(<Book>[]) List<Book> books,
    LearningGoal? goal,
  }) = _AiChatContextSelection;
}

@riverpod
class AiChatContextController extends _$AiChatContextController {
  @override
  AiChatContextSelection build() => const AiChatContextSelection();

  void toggleBook(Book book) {
    final exists = state.books.any((b) => b.id == book.id);
    state = state.copyWith(
      books: exists ? state.books.where((b) => b.id != book.id).toList() : [...state.books, book],
    );
  }

  void setSelection({required List<Book> books, required LearningGoal? goal}) {
    state = AiChatContextSelection(books: books, goal: goal);
  }

  void setGoal(LearningGoal? goal) => state = state.copyWith(goal: goal);

  void clear() => state = const AiChatContextSelection();
}
