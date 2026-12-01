import 'dart:convert';

import 'package:uuid/uuid.dart';
import 'package:norevya/core/errors/failure.dart';
import 'package:norevya/core/result/result.dart';
import 'package:norevya/data/local/database/daos/recommendation_dao.dart';
import 'package:norevya/data/local/database/tables/recommendation_events_table.dart';
import 'package:norevya/data/local/database/tables/recommendation_feedback_table.dart';
import 'package:norevya/data/mappers/recommendation_mapper.dart';
import 'package:norevya/domain/entities/recommendation_feedback.dart';
import 'package:norevya/domain/repositories/book_repository.dart';
import 'package:norevya/domain/repositories/recommendation_repository.dart';
import 'package:norevya/domain/repositories/tag_repository.dart';
import 'package:norevya/domain/repositories/user_preferences_repository.dart';
import 'package:norevya/domain/services/recommendation/recommendation_candidate.dart';
import 'package:norevya/domain/services/recommendation/recommendation_criteria.dart';
import 'package:norevya/domain/services/recommendation/recommendation_engine.dart';

class RecommendationRepositoryImpl implements RecommendationRepository {
  RecommendationRepositoryImpl(
    this._dao,
    this._bookRepository,
    this._tagRepository,
    this._preferencesRepository,
    this._engine,
  );

  final RecommendationDao _dao;
  final BookRepository _bookRepository;
  final TagRepository _tagRepository;
  final UserPreferencesRepository _preferencesRepository;
  final RecommendationEngine _engine;

  @override
  Future<RecommendationOutcome?> recommend(RecommendationCriteria criteria) async {
    final books = await _bookRepository.watchAll().first;
    final candidates = <RecommendationCandidate>[];
    for (final book in books) {
      final tags = await _tagRepository.getForBook(book.id);
      candidates.add(RecommendationCandidate(book: book, tags: tags));
    }

    final preferences = await _preferencesRepository.watch().first;
    final recentRows = await _dao.recentEvents();
    final recentHistory = recentRows.map(recommendationEventFromRow).toList();

    final result = _engine.recommend(
      criteria: criteria,
      candidates: candidates,
      preferences: preferences,
      recentHistory: recentHistory,
    );
    if (result == null) return null;

    final eventId = const Uuid().v4();
    await _dao.insertEvent(
      RecommendationEventsTableCompanion.insert(
        id: eventId,
        bookId: result.book.id,
        timestamp: DateTime.now(),
        criteriaSnapshot: _snapshotCriteria(criteria),
        confidenceLabel: result.confidenceLabel.name,
      ),
    );

    return RecommendationOutcome(result: result, eventId: eventId);
  }

  @override
  Future<Result<void>> recordFeedback({required String eventId, required RecommendationFeedbackType feedback}) async {
    try {
      await _dao.insertFeedback(
        RecommendationFeedbackTableCompanion.insert(
          id: const Uuid().v4(),
          eventId: eventId,
          feedbackType: feedback.name,
          timestamp: DateTime.now(),
        ),
      );
      return const Success(null);
    } catch (e) {
      return ResultError(DatabaseFailure('Could not save feedback', cause: e));
    }
  }

  String _snapshotCriteria(RecommendationCriteria c) {
    return jsonEncode({
      'mood': c.mood?.name,
      'energy': c.energy?.name,
      'availableTime': c.availableTime?.name,
      'purpose': c.purpose?.name,
      'preferredFormat': c.preferredFormat?.name,
      'preferredDifficulty': c.preferredDifficulty?.name,
      'fictionPreference': c.fictionPreference?.name,
      'continuityPreference': c.continuityPreference?.name,
      'screenPreference': c.screenPreference?.name,
      'somethingDifferent': c.somethingDifferent,
    });
  }
}
