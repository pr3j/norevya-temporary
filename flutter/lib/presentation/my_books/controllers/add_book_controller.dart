import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';
import 'package:norevya/domain/entities/book.dart';
import 'package:norevya/providers/repository_providers.dart';

part 'add_book_controller.g.dart';

@riverpod
class AddBookController extends _$AddBookController {
  @override
  FutureOr<void> build() {}

  /// Returns true on success. On failure, `state` carries the error for the
  /// screen to display and this returns false without throwing.
  Future<bool> submit({
    required String title,
    String? subtitle,
    required List<String> authorNames,
    required BookFormat format,
    required BookStatus status,
    String? language,
    int? pageCount,
    String? description,
    String? notes,
    double? rating,
    String? coverPath,
    String? isbn,
  }) async {
    state = const AsyncLoading();
    final now = DateTime.now();
    final book = Book(
      id: const Uuid().v4(),
      title: title.trim(),
      subtitle: subtitle,
      authors: authorNames,
      language: language,
      pageCount: pageCount,
      description: description,
      notes: notes,
      rating: rating,
      coverPath: coverPath,
      isbn: isbn,
      status: status,
      format: format,
      dateAdded: now,
      createdAt: now,
      updatedAt: now,
    );

    final result = await ref.read(bookRepositoryProvider).addBook(book);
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
