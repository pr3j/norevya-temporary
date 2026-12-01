import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:norevya/data/repositories/book_repository_impl.dart';
import 'package:norevya/data/repositories/collection_repository_impl.dart';
import 'package:norevya/data/repositories/ai_conversation_repository_impl.dart';
import 'package:norevya/data/repositories/ai_settings_repository_impl.dart';
import 'package:norevya/data/repositories/export_import_repository_impl.dart';
import 'package:norevya/data/repositories/journal_repository_impl.dart';
import 'package:norevya/data/repositories/learning_goal_repository_impl.dart';
import 'package:norevya/data/repositories/reading_session_repository_impl.dart';
import 'package:norevya/data/repositories/recommendation_repository_impl.dart';
import 'package:norevya/data/repositories/resource_repository_impl.dart';
import 'package:norevya/data/repositories/tag_repository_impl.dart';
import 'package:norevya/data/repositories/user_preferences_repository_impl.dart';
import 'package:norevya/domain/entities/ai_conversation.dart';
import 'package:norevya/domain/entities/ai_message.dart';
import 'package:norevya/domain/entities/ai_settings.dart';
import 'package:norevya/domain/entities/book.dart';
import 'package:norevya/domain/entities/collection.dart';
import 'package:norevya/domain/entities/journal_entry.dart';
import 'package:norevya/domain/entities/learning_goal.dart';
import 'package:norevya/domain/entities/learning_stage.dart';
import 'package:norevya/domain/entities/reading_session.dart';
import 'package:norevya/domain/entities/resource.dart';
import 'package:norevya/domain/entities/tag.dart';
import 'package:norevya/domain/entities/user_preferences.dart';
import 'package:norevya/domain/repositories/ai_conversation_repository.dart';
import 'package:norevya/domain/repositories/ai_settings_repository.dart';
import 'package:norevya/domain/repositories/book_repository.dart';
import 'package:norevya/domain/repositories/collection_repository.dart';
import 'package:norevya/domain/repositories/export_import_repository.dart';
import 'package:norevya/domain/repositories/journal_repository.dart';
import 'package:norevya/domain/repositories/learning_goal_repository.dart';
import 'package:norevya/domain/repositories/reading_session_repository.dart';
import 'package:norevya/domain/repositories/recommendation_repository.dart';
import 'package:norevya/domain/repositories/resource_repository.dart';
import 'package:norevya/domain/repositories/tag_repository.dart';
import 'package:norevya/domain/repositories/user_preferences_repository.dart';
import 'package:norevya/domain/services/recommendation/recommendation_engine.dart';
import 'package:norevya/providers/database_providers.dart';
import 'package:norevya/providers/service_providers.dart';
import 'package:norevya/services/sample_data_service.dart';

part 'repository_providers.g.dart';

@Riverpod(keepAlive: true)
UserPreferencesRepository userPreferencesRepository(Ref ref) {
  return UserPreferencesRepositoryImpl(ref.watch(userPreferencesDaoProvider));
}

@riverpod
Stream<UserPreferences> userPreferencesStream(Ref ref) {
  return ref.watch(userPreferencesRepositoryProvider).watch();
}

@Riverpod(keepAlive: true)
BookRepository bookRepository(Ref ref) {
  return BookRepositoryImpl(ref.watch(bookDaoProvider));
}

@riverpod
Stream<List<Book>> booksStream(Ref ref, {String? searchQuery}) {
  return ref.watch(bookRepositoryProvider).watchAll(searchQuery: searchQuery);
}

@riverpod
Stream<Book?> bookById(Ref ref, String bookId) {
  return ref.watch(bookRepositoryProvider).watchById(bookId);
}

@riverpod
Stream<List<Book>> booksInCollectionStream(Ref ref, String collectionId) {
  return ref.watch(bookRepositoryProvider).watchInCollection(collectionId);
}

@Riverpod(keepAlive: true)
TagRepository tagRepository(Ref ref) {
  return TagRepositoryImpl(ref.watch(tagDaoProvider));
}

@riverpod
Stream<List<Tag>> tagsStream(Ref ref) {
  return ref.watch(tagRepositoryProvider).watchAll();
}

@riverpod
Stream<List<Tag>> bookTagsStream(Ref ref, String bookId) {
  return ref.watch(tagRepositoryProvider).watchForBook(bookId);
}

@Riverpod(keepAlive: true)
CollectionRepository collectionRepository(Ref ref) {
  return CollectionRepositoryImpl(ref.watch(collectionDaoProvider));
}

@riverpod
Stream<List<Collection>> collectionsStream(Ref ref) {
  return ref.watch(collectionRepositoryProvider).watchAll();
}

@riverpod
Stream<List<Collection>> bookCollectionsStream(Ref ref, String bookId) {
  return ref.watch(collectionRepositoryProvider).watchForBook(bookId);
}

@Riverpod(keepAlive: true)
ReadingSessionRepository readingSessionRepository(Ref ref) {
  return ReadingSessionRepositoryImpl(ref.watch(readingSessionDaoProvider), ref.watch(bookRepositoryProvider));
}

@riverpod
Stream<List<ReadingSession>> readingSessionsForBookStream(Ref ref, String bookId) {
  return ref.watch(readingSessionRepositoryProvider).watchForBook(bookId);
}

@Riverpod(keepAlive: true)
JournalRepository journalRepository(Ref ref) {
  return JournalRepositoryImpl(ref.watch(journalDaoProvider));
}

@riverpod
Stream<List<JournalEntry>> journalEntriesStream(Ref ref) {
  return ref.watch(journalRepositoryProvider).watchAll();
}

@riverpod
Stream<JournalEntry?> journalEntryByIdStream(Ref ref, String entryId) {
  return ref.watch(journalRepositoryProvider).watchById(entryId);
}

@Riverpod(keepAlive: true)
RecommendationRepository recommendationRepository(Ref ref) {
  return RecommendationRepositoryImpl(
    ref.watch(recommendationDaoProvider),
    ref.watch(bookRepositoryProvider),
    ref.watch(tagRepositoryProvider),
    ref.watch(userPreferencesRepositoryProvider),
    const RecommendationEngine(),
  );
}

@Riverpod(keepAlive: true)
LearningGoalRepository learningGoalRepository(Ref ref) {
  return LearningGoalRepositoryImpl(ref.watch(learningGoalDaoProvider), ref.watch(bookDaoProvider));
}

@riverpod
Stream<List<LearningGoal>> learningGoalsStream(Ref ref) {
  return ref.watch(learningGoalRepositoryProvider).watchAll();
}

@riverpod
Stream<LearningGoal?> learningGoalByIdStream(Ref ref, String goalId) {
  return ref.watch(learningGoalRepositoryProvider).watchById(goalId);
}

@riverpod
Stream<List<LearningStage>> learningStagesStream(Ref ref, String goalId) {
  return ref.watch(learningGoalRepositoryProvider).watchStages(goalId);
}

@riverpod
Stream<List<Book>> learningGoalBooksStream(Ref ref, String goalId) {
  return ref.watch(learningGoalRepositoryProvider).watchLinkedBooks(goalId);
}

@Riverpod(keepAlive: true)
ResourceRepository resourceRepository(Ref ref) {
  return ResourceRepositoryImpl(ref.watch(resourceDaoProvider));
}

@riverpod
Stream<List<Resource>> resourcesForGoalStream(Ref ref, String goalId) {
  return ref.watch(resourceRepositoryProvider).watchForGoal(goalId);
}

@Riverpod(keepAlive: true)
AiSettingsRepository aiSettingsRepository(Ref ref) {
  return AiSettingsRepositoryImpl(
    ref.watch(aiSettingsDaoProvider),
    ref.watch(secureKeyStoreProvider),
    ref.watch(aiProviderProvider),
  );
}

@riverpod
Stream<AiSettings> aiSettingsStream(Ref ref) {
  return ref.watch(aiSettingsRepositoryProvider).watch();
}

@riverpod
Future<bool> hasStoredApiKey(Ref ref) {
  return ref.watch(aiSettingsRepositoryProvider).hasStoredKey();
}

@Riverpod(keepAlive: true)
AiConversationRepository aiConversationRepository(Ref ref) {
  return AiConversationRepositoryImpl(
    ref.watch(aiConversationDaoProvider),
    ref.watch(secureKeyStoreProvider),
    ref.watch(aiProviderProvider),
    ref.watch(aiSettingsRepositoryProvider),
  );
}

@riverpod
Future<String> currentAiConversationId(Ref ref) {
  return ref.watch(aiConversationRepositoryProvider).ensureConversation();
}

@riverpod
Stream<List<AiMessage>> aiMessagesStream(Ref ref, String conversationId) {
  return ref.watch(aiConversationRepositoryProvider).watchMessages(conversationId);
}

@Riverpod(keepAlive: true)
ExportImportRepository exportImportRepository(Ref ref) {
  return ExportImportRepositoryImpl(
    ref.watch(norevyaDatabaseProvider),
    ref.watch(readingSessionDaoProvider),
    ref.watch(bookRepositoryProvider),
    ref.watch(tagRepositoryProvider),
    ref.watch(collectionRepositoryProvider),
    ref.watch(readingSessionRepositoryProvider),
    ref.watch(journalRepositoryProvider),
    ref.watch(learningGoalRepositoryProvider),
    ref.watch(resourceRepositoryProvider),
    ref.watch(userPreferencesRepositoryProvider),
  );
}

@Riverpod(keepAlive: true)
SampleDataService sampleDataService(Ref ref) {
  return SampleDataService(ref.watch(exportImportRepositoryProvider));
}
