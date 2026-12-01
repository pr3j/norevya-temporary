import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:norevya/domain/entities/book.dart';
import 'package:norevya/providers/repository_providers.dart';

part 'book_details_controller.g.dart';

@riverpod
class BookDetailsController extends _$BookDetailsController {
  @override
  FutureOr<void> build() {}

  Future<bool> updateBook(Book book) async {
    state = const AsyncLoading();
    final result = await ref.read(bookRepositoryProvider).updateBook(book);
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

  Future<bool> setTags(String bookId, List<String> tagIds) async {
    final result = await ref.read(tagRepositoryProvider).setForBook(bookId, tagIds);
    return result.when(success: (_) => true, failure: (f) {
      state = AsyncError(f, StackTrace.current);
      return false;
    });
  }

  Future<bool> setCollections(String bookId, List<String> collectionIds) async {
    final result = await ref.read(collectionRepositoryProvider).setForBook(bookId, collectionIds);
    return result.when(success: (_) => true, failure: (f) {
      state = AsyncError(f, StackTrace.current);
      return false;
    });
  }

  Future<bool> deleteBook(String bookId) async {
    state = const AsyncLoading();
    final result = await ref.read(bookRepositoryProvider).deleteBook(bookId);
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
