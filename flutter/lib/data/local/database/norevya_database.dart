import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:norevya/data/local/database/tables/ai_conversations_table.dart';
import 'package:norevya/data/local/database/tables/ai_messages_table.dart';
import 'package:norevya/data/local/database/tables/ai_settings_table.dart';
import 'package:norevya/data/local/database/tables/authors_table.dart';
import 'package:norevya/data/local/database/tables/book_authors_table.dart';
import 'package:norevya/data/local/database/tables/book_collections_table.dart';
import 'package:norevya/data/local/database/tables/book_resources_table.dart';
import 'package:norevya/data/local/database/tables/book_tags_table.dart';
import 'package:norevya/data/local/database/tables/books_table.dart';
import 'package:norevya/data/local/database/tables/collections_table.dart';
import 'package:norevya/data/local/database/tables/journal_entries_table.dart';
import 'package:norevya/data/local/database/tables/learning_goal_books_table.dart';
import 'package:norevya/data/local/database/tables/learning_goal_resources_table.dart';
import 'package:norevya/data/local/database/tables/learning_goals_table.dart';
import 'package:norevya/data/local/database/tables/learning_stages_table.dart';
import 'package:norevya/data/local/database/tables/reading_sessions_table.dart';
import 'package:norevya/data/local/database/tables/recommendation_events_table.dart';
import 'package:norevya/data/local/database/tables/recommendation_feedback_table.dart';
import 'package:norevya/data/local/database/tables/resources_table.dart';
import 'package:norevya/data/local/database/tables/tags_table.dart';
import 'package:norevya/data/local/database/tables/user_preferences_table.dart';

part 'norevya_database.g.dart';

@DriftDatabase(tables: [
  UserPreferencesTable,
  AuthorsTable,
  BooksTable,
  BookAuthorsTable,
  TagsTable,
  BookTagsTable,
  CollectionsTable,
  BookCollectionsTable,
  ReadingSessionsTable,
  JournalEntriesTable,
  RecommendationEventsTable,
  RecommendationFeedbackTable,
  LearningGoalsTable,
  LearningStagesTable,
  LearningGoalBooksTable,
  ResourcesTable,
  LearningGoalResourcesTable,
  BookResourcesTable,
  AiSettingsTable,
  AiConversationsTable,
  AiMessagesTable,
])
class NorevyaDatabase extends _$NorevyaDatabase {
  NorevyaDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(authorsTable);
            await m.createTable(booksTable);
            await m.createTable(bookAuthorsTable);
          }
          if (from < 3) {
            await m.createTable(tagsTable);
            await m.createTable(bookTagsTable);
            await m.createTable(collectionsTable);
            await m.createTable(bookCollectionsTable);
          }
          if (from < 4) {
            await m.createTable(readingSessionsTable);
            await m.createTable(journalEntriesTable);
          }
          if (from < 5) {
            await m.createTable(recommendationEventsTable);
            await m.createTable(recommendationFeedbackTable);
          }
          if (from < 6) {
            await m.createTable(learningGoalsTable);
            await m.createTable(learningStagesTable);
            await m.createTable(learningGoalBooksTable);
            await m.createTable(resourcesTable);
            await m.createTable(learningGoalResourcesTable);
            await m.createTable(bookResourcesTable);
          }
          if (from < 7) {
            await m.createTable(aiSettingsTable);
            await m.createTable(aiConversationsTable);
            await m.createTable(aiMessagesTable);
          }
        },
      );

  /// Wipes every table — used only by Settings > "Clear all local data",
  /// which requires its own explicit, strongly-worded confirmation before
  /// ever calling this.
  Future<void> clearAllTables() async {
    await transaction(() async {
      for (final table in allTables) {
        await delete(table).go();
      }
    });
  }
}

QueryExecutor _openConnection() => driftDatabase(name: 'norevya');
