import 'package:freezed_annotation/freezed_annotation.dart';

part 'journal_entry.freezed.dart';

@freezed
class JournalEntry with _$JournalEntry {
  const factory JournalEntry({
    required String id,
    required String title,
    required String body,
    String? bookId,
    int? pageNumber,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _JournalEntry;
}
