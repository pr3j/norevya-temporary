import 'package:norevya/core/result/result.dart';

class ImportSummary {
  const ImportSummary({
    required this.booksAdded,
    required this.collectionsAdded,
    required this.tagsAdded,
    required this.journalEntriesAdded,
    required this.learningGoalsAdded,
    required this.resourcesAdded,
  });
  final int booksAdded;
  final int collectionsAdded;
  final int tagsAdded;
  final int journalEntriesAdded;
  final int learningGoalsAdded;
  final int resourcesAdded;
}

abstract interface class ExportImportRepository {
  /// Everything the user actually created: books (with authors, tags,
  /// collections, reading sessions), collections, tags, journal entries,
  /// learning goals (with stages, linked books, resources), and reading
  /// preferences. Deliberately excludes AI conversations/settings (the API
  /// key is never exportable regardless — it isn't even in the database)
  /// and recommendation history (internal, not user-authored content).
  Future<Result<String>> exportToJson();

  /// Always additive — every imported item becomes a new record with a
  /// fresh id. Never overwrites or deletes anything already in the
  /// library, so a bad or partial import can't destroy existing data.
  Future<Result<ImportSummary>> importFromJson(String json);

  Future<Result<void>> clearAllData();
}
