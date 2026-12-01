import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:norevya/domain/entities/book.dart';
import 'package:norevya/providers/repository_providers.dart';

part 'edit_book_controller.g.dart';

@riverpod
class EditBookController extends _$EditBookController {
  @override
  FutureOr<void> build() {}

  Future<bool> submit(Book updatedBook) async {
    state = const AsyncLoading();
    final result = await ref.read(bookRepositoryProvider).updateBook(updatedBook);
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
