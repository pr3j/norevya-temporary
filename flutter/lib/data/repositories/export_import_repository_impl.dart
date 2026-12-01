import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:uuid/uuid.dart';
import 'package:norevya/core/errors/failure.dart';
import 'package:norevya/core/result/result.dart';
import 'package:norevya/data/local/database/daos/reading_session_dao.dart';
import 'package:norevya/data/local/database/norevya_database.dart';
import 'package:norevya/data/local/database/tables/reading_sessions_table.dart';
import 'package:norevya/domain/entities/book.dart';
import 'package:norevya/domain/entities/journal_entry.dart';
import 'package:norevya/domain/entities/learning_goal.dart';
import 'package:norevya/domain/entities/mood.dart';
import 'package:norevya/domain/entities/resource.dart';
import 'package:norevya/domain/entities/tag.dart';
import 'package:norevya/domain/repositories/book_repository.dart';
import 'package:norevya/domain/repositories/collection_repository.dart';
import 'package:norevya/domain/repositories/export_import_repository.dart';
import 'package:norevya/domain/repositories/journal_repository.dart';
import 'package:norevya/domain/repositories/learning_goal_repository.dart';
import 'package:norevya/domain/repositories/reading_session_repository.dart';
import 'package:norevya/domain/repositories/resource_repository.dart';
import 'package:norevya/domain/repositories/tag_repository.dart';
import 'package:norevya/domain/repositories/user_preferences_repository.dart';

/// Orchestrates across every content repository. Reading-session import
/// needs arbitrary historical timestamps that the normal "start now"
/// repository methods don't support, so this is the one place in the app
/// that reaches past a repository interface to a DAO directly — a
/// deliberate exception for bulk historical data, not a precedent.
class ExportImportRepositoryImpl implements ExportImportRepository {
  ExportImportRepositoryImpl(
    this._db,
    this._readingSessionDao,
    this._bookRepository,
    this._tagRepository,
    this._collectionRepository,
    this._readingSessionRepository,
    this._journalRepository,
    this._learningGoalRepository,
    this._resourceRepository,
    this._preferencesRepository,
  );

  final NorevyaDatabase _db;
  final ReadingSessionDao _readingSessionDao;
  final BookRepository _bookRepository;
  final TagRepository _tagRepository;
  final CollectionRepository _collectionRepository;
  final ReadingSessionRepository _readingSessionRepository;
  final JournalRepository _journalRepository;
  final LearningGoalRepository _learningGoalRepository;
  final ResourceRepository _resourceRepository;
  final UserPreferencesRepository _preferencesRepository;

  static const _formatVersion = 1;

  @override
  Future<Result<String>> exportToJson() async {
    try {
      final books = await _bookRepository.watchAll().first;
      final collections = await _collectionRepository.watchAll().first;
      final tags = await _tagRepository.watchAll().first;
      final journalEntries = await _journalRepository.watchAll().first;
      final learningGoals = await _learningGoalRepository.watchAll().first;
      final preferences = await _preferencesRepository.watch().first;
      final bookById = {for (final b in books) b.id: b};

      final bookJson = <Map<String, dynamic>>[];
      for (final book in books) {
        final bookTags = await _tagRepository.watchForBook(book.id).first;
        final bookCollections = await _collectionRepository.watchForBook(book.id).first;
        final sessions = await _readingSessionRepository.watchForBook(book.id).first;
        bookJson.add({
          'title': book.title,
          'subtitle': book.subtitle,
          'authors': book.authors,
          'isbn': book.isbn,
          'edition': book.edition,
          'publisher': book.publisher,
          'publicationYear': book.publicationYear,
          'pageCount': book.pageCount,
          'language': book.language,
          'description': book.description,
          'userSummary': book.userSummary,
          'rating': book.rating,
          'notes': book.notes,
          'difficulty': book.difficulty?.name,
          'estimatedReadingMinutes': book.estimatedReadingMinutes,
          'location': book.location,
          'availabilityLink': book.availabilityLink,
          'purchaseLink': book.purchaseLink,
          'status': book.status.name,
          'format': book.format.name,
          'currentPage': book.currentPage,
          'progressPercent': book.progressPercent,
          'favorite': book.favorite,
          'recommendationEligible': book.recommendationEligible,
          'doNotRecommend': book.doNotRecommend,
          'dateAdded': book.dateAdded.toIso8601String(),
          'tags': bookTags.map((t) => {'name': t.name, 'kind': t.kind.name}).toList(),
          'collections': bookCollections.map((c) => c.name).toList(),
          'readingSessions': sessions
              .map((s) => {
                    'startTime': s.startTime.toIso8601String(),
                    'endTime': s.endTime?.toIso8601String(),
                    'durationMinutes': s.durationMinutes,
                    'pagesRead': s.pagesRead,
                    'moodBefore': s.moodBefore?.name,
                    'moodAfter': s.moodAfter?.name,
                    'focusLevel': s.focusLevel,
                    'note': s.note,
                  })
              .toList(),
        });
      }

      final journalJson = journalEntries
          .map((entry) => {
                'title': entry.title,
                'body': entry.body,
                'linkedBookTitle': entry.bookId != null ? bookById[entry.bookId]?.title : null,
                'pageNumber': entry.pageNumber,
                'createdAt': entry.createdAt.toIso8601String(),
              })
          .toList();

      final goalsJson = <Map<String, dynamic>>[];
      for (final goal in learningGoals) {
        final stages = await _learningGoalRepository.watchStages(goal.id).first;
        final linkedBooks = await _learningGoalRepository.watchLinkedBooks(goal.id).first;
        final resources = await _resourceRepository.watchForGoal(goal.id).first;
        goalsJson.add({
          'title': goal.title,
          'description': goal.description,
          'currentLevel': goal.currentLevel,
          'desiredOutcome': goal.desiredOutcome,
          'weeklyMinutesAvailable': goal.weeklyMinutesAvailable,
          'nextAction': goal.nextAction,
          'notes': goal.notes,
          'targetDate': goal.targetDate?.toIso8601String(),
          'stages': stages.map((s) => {'name': s.name, 'completed': s.completed}).toList(),
          'linkedBookTitles': linkedBooks.map((b) => b.title).toList(),
          'resources': resources
              .map((r) => {
                    'title': r.title,
                    'url': r.url,
                    'type': r.type.name,
                    'description': r.description,
                    'creator': r.creator,
                    'completed': r.completed,
                  })
              .toList(),
        });
      }

      final export = {
        'formatVersion': _formatVersion,
        'exportedAt': DateTime.now().toIso8601String(),
        'preferences': {
          'displayName': preferences.displayName,
          'preferredLanguage': preferences.preferredLanguage,
          'readingLanguages': preferences.readingLanguages,
          'preferredGenres': preferences.preferredGenres,
          'preferredFormats': preferences.preferredFormats,
          'moodPreferences': preferences.moodPreferences,
          'typicalSessionMinutes': preferences.typicalSessionMinutes,
          'difficultyPreference': preferences.difficultyPreference,
        },
        'collections': collections.map((c) => {'name': c.name, 'description': c.description}).toList(),
        'tags': tags.map((t) => {'name': t.name, 'kind': t.kind.name}).toList(),
        'books': bookJson,
        'journalEntries': journalJson,
        'learningGoals': goalsJson,
      };

      return Success(const JsonEncoder.withIndent('  ').convert(export));
    } catch (e) {
      return ResultError(UnknownFailure('Could not export your data', cause: e));
    }
  }

  @override
  Future<Result<ImportSummary>> importFromJson(String jsonString) async {
    try {
      final data = jsonDecode(jsonString) as Map<String, dynamic>;

      var tagsAdded = 0, collectionsAdded = 0, booksAdded = 0;
      var journalAdded = 0, goalsAdded = 0, resourcesAdded = 0;

      final collectionNameToId = <String, String>{};
      for (final raw in (data['collections'] as List<dynamic>? ?? const [])) {
        final map = raw as Map<String, dynamic>;
        final result = await _collectionRepository.create(
          map['name'] as String,
          description: map['description'] as String?,
        );
        result.when(
          success: (c) {
            collectionNameToId[c.name] = c.id;
            collectionsAdded++;
          },
          failure: (_) {},
        );
      }

      final bookTitleToId = <String, String>{};
      for (final raw in (data['books'] as List<dynamic>? ?? const [])) {
        final map = raw as Map<String, dynamic>;
        final id = const Uuid().v4();
        final now = DateTime.now();
        final book = Book(
          id: id,
          title: map['title'] as String,
          subtitle: map['subtitle'] as String?,
          authors: (map['authors'] as List<dynamic>? ?? const []).cast<String>(),
          isbn: map['isbn'] as String?,
          edition: map['edition'] as String?,
          publisher: map['publisher'] as String?,
          publicationYear: map['publicationYear'] as int?,
          pageCount: map['pageCount'] as int?,
          language: map['language'] as String?,
          description: map['description'] as String?,
          userSummary: map['userSummary'] as String?,
          rating: (map['rating'] as num?)?.toDouble(),
          notes: map['notes'] as String?,
          difficulty: map['difficulty'] != null ? BookDifficulty.values.byName(map['difficulty'] as String) : null,
          estimatedReadingMinutes: map['estimatedReadingMinutes'] as int?,
          location: map['location'] as String?,
          availabilityLink: map['availabilityLink'] as String?,
          purchaseLink: map['purchaseLink'] as String?,
          status: map['status'] != null ? BookStatus.values.byName(map['status'] as String) : BookStatus.wantToRead,
          format: map['format'] != null ? BookFormat.values.byName(map['format'] as String) : BookFormat.physical,
          currentPage: map['currentPage'] as int?,
          progressPercent: (map['progressPercent'] as num?)?.toDouble(),
          favorite: map['favorite'] as bool? ?? false,
          recommendationEligible: map['recommendationEligible'] as bool? ?? true,
          doNotRecommend: map['doNotRecommend'] as bool? ?? false,
          dateAdded: map['dateAdded'] != null ? DateTime.parse(map['dateAdded'] as String) : now,
          createdAt: now,
          updatedAt: now,
        );

        final result = await _bookRepository.addBook(book);
        if (!result.isSuccess) continue;
        booksAdded++;
        bookTitleToId[book.title] = id;

        final tagMaps = (map['tags'] as List<dynamic>? ?? const []).cast<Map<String, dynamic>>();
        if (tagMaps.isNotEmpty) {
          final tagIds = <String>[];
          for (final t in tagMaps) {
            final kind = TagKind.values.byName(t['kind'] as String);
            final r = await _tagRepository.findOrCreate(t['name'] as String, kind);
            r.when(
              success: (tag) {
                tagIds.add(tag.id);
                tagsAdded++;
              },
              failure: (_) {},
            );
          }
          await _tagRepository.setForBook(id, tagIds);
        }

        final collectionNames = (map['collections'] as List<dynamic>? ?? const []).cast<String>();
        if (collectionNames.isNotEmpty) {
          final ids = collectionNames.map((n) => collectionNameToId[n]).whereType<String>().toList();
          if (ids.isNotEmpty) await _collectionRepository.setForBook(id, ids);
        }

        final sessionMaps = (map['readingSessions'] as List<dynamic>? ?? const []).cast<Map<String, dynamic>>();
        for (final s in sessionMaps) {
          await _readingSessionDao.insertHistoricalSession(
            ReadingSessionsTableCompanion.insert(
              id: const Uuid().v4(),
              bookId: id,
              startTime: DateTime.parse(s['startTime'] as String),
              createdAt: now,
              endTime: s['endTime'] != null ? Value(DateTime.parse(s['endTime'] as String)) : const Value.absent(),
              durationMinutes: Value(s['durationMinutes'] as int?),
              pagesRead: Value(s['pagesRead'] as int?),
              moodBefore: Value(s['moodBefore'] as String?),
              moodAfter: Value(s['moodAfter'] as String?),
              focusLevel: Value(s['focusLevel'] as int?),
              note: Value(s['note'] as String?),
            ),
          );
        }
      }

      for (final raw in (data['journalEntries'] as List<dynamic>? ?? const [])) {
        final map = raw as Map<String, dynamic>;
        final linkedTitle = map['linkedBookTitle'] as String?;
        final entry = JournalEntry(
          id: const Uuid().v4(),
          title: map['title'] as String,
          body: map['body'] as String,
          bookId: linkedTitle != null ? bookTitleToId[linkedTitle] : null,
          pageNumber: map['pageNumber'] as int?,
          createdAt: map['createdAt'] != null ? DateTime.parse(map['createdAt'] as String) : DateTime.now(),
          updatedAt: DateTime.now(),
        );
        final result = await _journalRepository.save(entry);
        if (result.isSuccess) journalAdded++;
      }

      for (final raw in (data['learningGoals'] as List<dynamic>? ?? const [])) {
        final map = raw as Map<String, dynamic>;
        final goalId = const Uuid().v4();
        final now = DateTime.now();
        final goal = LearningGoal(
          id: goalId,
          title: map['title'] as String,
          description: map['description'] as String?,
          currentLevel: map['currentLevel'] as String?,
          desiredOutcome: map['desiredOutcome'] as String?,
          weeklyMinutesAvailable: map['weeklyMinutesAvailable'] as int?,
          nextAction: map['nextAction'] as String?,
          notes: map['notes'] as String?,
          targetDate: map['targetDate'] != null ? DateTime.parse(map['targetDate'] as String) : null,
          createdAt: now,
          updatedAt: now,
        );
        final result = await _learningGoalRepository.save(goal);
        if (!result.isSuccess) continue;
        goalsAdded++;

        // save() auto-seeds the six standard stages; remove them and use
        // the imported stage list instead, so re-importing doesn't produce
        // twelve stages on a goal that started with six custom ones.
        final seededStages = await _learningGoalRepository.watchStages(goalId).first;
        for (final s in seededStages) {
          await _learningGoalRepository.deleteStage(s.id);
        }
        for (final raw in (map['stages'] as List<dynamic>? ?? const [])) {
          final stageMap = raw as Map<String, dynamic>;
          await _learningGoalRepository.addStage(goalId, stageMap['name'] as String);
        }
        final freshStages = await _learningGoalRepository.watchStages(goalId).first;
        final importedStages = (map['stages'] as List<dynamic>? ?? const []).cast<Map<String, dynamic>>();
        for (var i = 0; i < freshStages.length && i < importedStages.length; i++) {
          if (importedStages[i]['completed'] == true) {
            await _learningGoalRepository.setStageCompleted(freshStages[i].id, true);
          }
        }

        final linkedTitles = (map['linkedBookTitles'] as List<dynamic>? ?? const []).cast<String>();
        for (final title in linkedTitles) {
          final bookId = bookTitleToId[title];
          if (bookId != null) await _learningGoalRepository.linkBook(goalId, bookId);
        }

        for (final raw in (map['resources'] as List<dynamic>? ?? const [])) {
          final resourceMap = raw as Map<String, dynamic>;
          final result = await _resourceRepository.create(
            title: resourceMap['title'] as String,
            url: resourceMap['url'] as String,
            type: resourceMap['type'] != null ? ResourceType.values.byName(resourceMap['type'] as String) : ResourceType.article,
            description: resourceMap['description'] as String?,
            creator: resourceMap['creator'] as String?,
            learningGoalId: goalId,
          );
          if (result.isSuccess) resourcesAdded++;
        }
      }

      return Success(ImportSummary(
        booksAdded: booksAdded,
        collectionsAdded: collectionsAdded,
        tagsAdded: tagsAdded,
        journalEntriesAdded: journalAdded,
        learningGoalsAdded: goalsAdded,
        resourcesAdded: resourcesAdded,
      ));
    } catch (e) {
      return ResultError(ValidationFailure('Could not read this file — it may not be a valid Norevya export.', cause: e));
    }
  }

  @override
  Future<Result<void>> clearAllData() async {
    try {
      await _db.clearAllTables();
      return const Success(null);
    } catch (e) {
      return ResultError(DatabaseFailure('Could not clear local data', cause: e));
    }
  }
}
