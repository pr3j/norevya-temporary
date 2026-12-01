import 'package:flutter_test/flutter_test.dart';
import 'package:norevya/domain/entities/book.dart';
import 'package:norevya/domain/entities/mood.dart';
import 'package:norevya/domain/entities/recommendation_event.dart';
import 'package:norevya/domain/entities/tag.dart';
import 'package:norevya/domain/entities/user_preferences.dart';
import 'package:norevya/domain/services/recommendation/recommendation_candidate.dart';
import 'package:norevya/domain/services/recommendation/recommendation_criteria.dart';
import 'package:norevya/domain/services/recommendation/recommendation_engine.dart';
import 'package:norevya/domain/services/recommendation/recommendation_result.dart';

Book _book({
  required String id,
  required String title,
  BookStatus status = BookStatus.wantToRead,
  BookFormat format = BookFormat.physical,
  bool doNotRecommend = false,
  bool recommendationEligible = true,
  bool favorite = false,
  double? rating,
  int? pageCount,
  int? estimatedReadingMinutes,
  String? language,
  BookDifficulty? difficulty,
}) {
  final now = DateTime(2026, 1, 1);
  return Book(
    id: id,
    title: title,
    status: status,
    format: format,
    doNotRecommend: doNotRecommend,
    recommendationEligible: recommendationEligible,
    favorite: favorite,
    rating: rating,
    pageCount: pageCount,
    estimatedReadingMinutes: estimatedReadingMinutes,
    language: language,
    difficulty: difficulty,
    dateAdded: now,
    createdAt: now,
    updatedAt: now,
  );
}

RecommendationCandidate _candidate(Book book, {List<Tag> tags = const []}) {
  return RecommendationCandidate(book: book, tags: tags);
}

UserPreferences _prefs() {
  final now = DateTime(2026, 1, 1);
  return UserPreferences(createdAt: now, updatedAt: now);
}

void main() {
  const engine = RecommendationEngine();

  group('RecommendationEngine', () {
    test('handles an empty library by returning null', () {
      final result = engine.recommend(
        criteria: const RecommendationCriteria(),
        candidates: const [],
        preferences: _prefs(),
      );
      expect(result, isNull);
    });

    test('excludes unavailable books (recommendation-ineligible)', () {
      final ineligible = _book(id: '1', title: 'Ineligible', recommendationEligible: false);
      final result = engine.recommend(
        criteria: const RecommendationCriteria(),
        candidates: [_candidate(ineligible)],
        preferences: _prefs(),
      );
      expect(result, isNull);
    });

    test('respects "do not recommend"', () {
      final excluded = _book(id: '1', title: 'Excluded', doNotRecommend: true);
      final eligible = _book(id: '2', title: 'Eligible');
      final result = engine.recommend(
        criteria: const RecommendationCriteria(),
        candidates: [_candidate(excluded), _candidate(eligible)],
        preferences: _prefs(),
      );
      expect(result?.book.id, '2');
    });

    test('excludes abandoned books unless explicitly included', () {
      final abandoned = _book(id: '1', title: 'Abandoned', status: BookStatus.abandoned);

      final excluding = engine.recommend(
        criteria: const RecommendationCriteria(),
        candidates: [_candidate(abandoned)],
        preferences: _prefs(),
      );
      expect(excluding, isNull);

      final including = engine.recommend(
        criteria: const RecommendationCriteria(includeAbandoned: true),
        candidates: [_candidate(abandoned)],
        preferences: _prefs(),
      );
      expect(including?.book.id, '1');
    });

    test('matches time: prefers a book that fits the available window', () {
      final short = _book(id: 'short', title: 'Short', estimatedReadingMinutes: 20);
      final long = _book(id: 'long', title: 'Long', estimatedReadingMinutes: 600);
      final result = engine.recommend(
        criteria: const RecommendationCriteria(availableTime: AvailableTime.fifteenToThirty),
        candidates: [_candidate(short), _candidate(long)],
        preferences: _prefs(),
      );
      expect(result?.book.id, 'short');
      expect(result?.matchedFactors, contains('fits in the time you have'));
    });

    test('matches mood: prefers a book tagged with the requested mood', () {
      final calmBook = _book(id: 'calm', title: 'Calm book');
      final otherBook = _book(id: 'other', title: 'Other book');
      final result = engine.recommend(
        criteria: const RecommendationCriteria(mood: ReadingMood.calm),
        candidates: [
          _candidate(calmBook, tags: const [Tag(id: 't1', name: 'Calm', kind: TagKind.mood)]),
          _candidate(otherBook),
        ],
        preferences: _prefs(),
      );
      expect(result?.book.id, 'calm');
    });

    test('continuing a current book wins strongly when continuity is requested', () {
      final inProgress = _book(id: 'wip', title: 'In progress', status: BookStatus.reading);
      final favorite = _book(id: 'fav', title: 'Favorite', favorite: true, rating: 5);
      final result = engine.recommend(
        criteria: const RecommendationCriteria(continuityPreference: ContinuityPreference.continueExisting),
        candidates: [_candidate(inProgress), _candidate(favorite)],
        preferences: _prefs(),
      );
      expect(result?.book.id, 'wip');
    });

    test('excludes in-progress books when the user wants something new', () {
      final inProgress = _book(id: 'wip', title: 'In progress', status: BookStatus.reading);
      final fresh = _book(id: 'fresh', title: 'Fresh');
      final result = engine.recommend(
        criteria: const RecommendationCriteria(continuityPreference: ContinuityPreference.startNew),
        candidates: [_candidate(inProgress), _candidate(fresh)],
        preferences: _prefs(),
      );
      expect(result?.book.id, 'fresh');
    });

    test('applies a recent-recommendation penalty', () {
      final recentlyShown = _book(id: 'recent', title: 'Recently shown', favorite: true, rating: 5);
      final untouched = _book(id: 'fresh', title: 'Untouched');
      final history = [
        RecommendationEvent(
          id: 'e1',
          bookId: 'recent',
          timestamp: DateTime(2026, 1, 1),
          criteriaSnapshot: '{}',
          confidenceLabel: ConfidenceLabel.good,
        ),
      ];
      final result = engine.recommend(
        criteria: const RecommendationCriteria(),
        candidates: [_candidate(recentlyShown), _candidate(untouched)],
        preferences: _prefs(),
        recentHistory: history,
      );
      expect(result?.book.id, 'fresh');
    });

    test('applies diversity: "something different" favors an unshown book over a favorite', () {
      final favorite = _book(id: 'fav', title: 'Usual favorite', favorite: true, rating: 5);
      final untouched = _book(id: 'untouched', title: 'Untouched shelf book');
      final result = engine.recommend(
        criteria: const RecommendationCriteria(somethingDifferent: true),
        candidates: [_candidate(favorite), _candidate(untouched)],
        preferences: _prefs(),
      );
      expect(result?.book.id, 'untouched');
    });

    test('respects an explicit format preference', () {
      final ebook = _book(id: 'ebook', title: 'Ebook', format: BookFormat.ebook);
      final physical = _book(id: 'physical', title: 'Physical', format: BookFormat.physical);
      final result = engine.recommend(
        criteria: const RecommendationCriteria(preferredFormat: BookFormat.audiobook),
        candidates: [_candidate(ebook), _candidate(physical)],
        preferences: _prefs(),
      );
      expect(result, isNull);
    });

    test('excludes finished books from suggestions', () {
      final finished = _book(id: 'finished', title: 'Finished', status: BookStatus.finished);
      final result = engine.recommend(
        criteria: const RecommendationCriteria(),
        candidates: [_candidate(finished)],
        preferences: _prefs(),
      );
      expect(result, isNull);
    });

    test('is deterministic for identical input', () {
      final a = _book(id: 'a', title: 'A', favorite: true, rating: 5);
      final b = _book(id: 'b', title: 'B', favorite: true, rating: 5);
      const criteria = RecommendationCriteria(mood: ReadingMood.calm);
      final candidates = [_candidate(a), _candidate(b)];

      final first = engine.recommend(criteria: criteria, candidates: candidates, preferences: _prefs());
      final second = engine.recommend(criteria: criteria, candidates: candidates, preferences: _prefs());

      expect(first?.book.id, second?.book.id);
      expect(first?.score, second?.score);
    });
  });
}
