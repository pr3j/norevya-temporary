import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:norevya/domain/entities/journal_entry.dart';
import 'package:norevya/providers/repository_providers.dart';

part 'journal_entry_controller.g.dart';

@riverpod
class JournalEntryController extends _$JournalEntryController {
  @override
  FutureOr<void> build() {}

  Future<bool> save(JournalEntry entry) async {
    state = const AsyncLoading();
    final result = await ref.read(journalRepositoryProvider).save(entry);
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

  Future<bool> delete(String id) async {
    state = const AsyncLoading();
    final result = await ref.read(journalRepositoryProvider).delete(id);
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
