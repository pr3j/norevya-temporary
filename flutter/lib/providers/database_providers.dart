import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:norevya/data/local/database/daos/book_dao.dart';
import 'package:norevya/data/local/database/daos/collection_dao.dart';
import 'package:norevya/data/local/database/daos/ai_conversation_dao.dart';
import 'package:norevya/data/local/database/daos/ai_settings_dao.dart';
import 'package:norevya/data/local/database/daos/journal_dao.dart';
import 'package:norevya/data/local/database/daos/learning_goal_dao.dart';
import 'package:norevya/data/local/database/daos/reading_session_dao.dart';
import 'package:norevya/data/local/database/daos/recommendation_dao.dart';
import 'package:norevya/data/local/database/daos/resource_dao.dart';
import 'package:norevya/data/local/database/daos/tag_dao.dart';
import 'package:norevya/data/local/database/daos/user_preferences_dao.dart';
import 'package:norevya/data/local/database/norevya_database.dart';

part 'database_providers.g.dart';

@Riverpod(keepAlive: true)
NorevyaDatabase norevyaDatabase(Ref ref) {
  final db = NorevyaDatabase();
  ref.onDispose(db.close);
  return db;
}

@Riverpod(keepAlive: true)
UserPreferencesDao userPreferencesDao(Ref ref) {
  return UserPreferencesDao(ref.watch(norevyaDatabaseProvider));
}

@Riverpod(keepAlive: true)
BookDao bookDao(Ref ref) {
  return BookDao(ref.watch(norevyaDatabaseProvider));
}

@Riverpod(keepAlive: true)
TagDao tagDao(Ref ref) {
  return TagDao(ref.watch(norevyaDatabaseProvider));
}

@Riverpod(keepAlive: true)
CollectionDao collectionDao(Ref ref) {
  return CollectionDao(ref.watch(norevyaDatabaseProvider));
}

@Riverpod(keepAlive: true)
ReadingSessionDao readingSessionDao(Ref ref) {
  return ReadingSessionDao(ref.watch(norevyaDatabaseProvider));
}

@Riverpod(keepAlive: true)
JournalDao journalDao(Ref ref) {
  return JournalDao(ref.watch(norevyaDatabaseProvider));
}

@Riverpod(keepAlive: true)
RecommendationDao recommendationDao(Ref ref) {
  return RecommendationDao(ref.watch(norevyaDatabaseProvider));
}

@Riverpod(keepAlive: true)
LearningGoalDao learningGoalDao(Ref ref) {
  return LearningGoalDao(ref.watch(norevyaDatabaseProvider));
}

@Riverpod(keepAlive: true)
ResourceDao resourceDao(Ref ref) {
  return ResourceDao(ref.watch(norevyaDatabaseProvider));
}

@Riverpod(keepAlive: true)
AiSettingsDao aiSettingsDao(Ref ref) {
  return AiSettingsDao(ref.watch(norevyaDatabaseProvider));
}

@Riverpod(keepAlive: true)
AiConversationDao aiConversationDao(Ref ref) {
  return AiConversationDao(ref.watch(norevyaDatabaseProvider));
}
