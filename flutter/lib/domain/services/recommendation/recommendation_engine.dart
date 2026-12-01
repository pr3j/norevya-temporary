import 'package:norevya/domain/entities/book.dart';
import 'package:norevya/domain/entities/mood.dart';
import 'package:norevya/domain/entities/recommendation_event.dart';
import 'package:norevya/domain/entities/recommendation_feedback.dart';
import 'package:norevya/domain/entities/tag.dart';
import 'package:norevya/domain/entities/user_preferences.dart';
import 'package:norevya/domain/services/recommendation/recommendation_candidate.dart';
import 'package:norevya/domain/services/recommendation/recommendation_criteria.dart';
import 'package:norevya/domain/services/recommendation/recommendation_result.dart';

class _Weights {
  _Weights._();
  static const moodMatch = 25.0;
  static const timeMatch = 20.0;
  static const purposeMatch = 12.0;
  static const energyFit = 10.0;
  static const favorite = 15.0;
  static const personalRating = 15.0;
  static const continuitySoft = 15.0;
  static const continuityStrong = 1000.0;
  static const recentPenalty = -30.0;
  static const diversityBase = 8.0;
  static const diversityBoosted = 40.0;
}

class _ScoredCandidate {
  const _ScoredCandidate({required this.candidate, required this.score, required this.matchedFactors});
  final RecommendationCandidate candidate;
  final double score;
  final List<String> matchedFactors;
}

/// Pure domain logic — no Flutter, no database. Deterministic for the same
/// input every time (the "something different" toggle changes *which*
/// factors are weighted, not whether the outcome is reproducible).
class RecommendationEngine {
  const RecommendationEngine();

  RecommendationResult? recommend({
    required RecommendationCriteria criteria,
    required List<RecommendationCandidate> candidates,
    required UserPreferences preferences,
    List<RecommendationEvent> recentHistory = const [],
  }) {
    final recentBookIds = (recentHistory.toList()..sort((a, b) => b.timestamp.compareTo(a.timestamp)))
        .take(5)
        .map((e) => e.bookId)
        .toSet();

    final scored = <_ScoredCandidate>[];

    for (final candidate in candidates) {
      final book = candidate.book;

      // --- Hard exclusions ---
      if (book.doNotRecommend) continue;
      if (!book.recommendationEligible) continue;
      if (book.status == BookStatus.finished) continue;
      if (book.status == BookStatus.abandoned && !criteria.includeAbandoned) continue;
      if (criteria.continuityPreference == ContinuityPreference.startNew &&
          (book.status == BookStatus.reading || book.status == BookStatus.rereading)) {
        continue;
      }
      if (criteria.language != null &&
          book.language != null &&
          book.language!.toLowerCase() != criteria.language!.toLowerCase()) {
        continue;
      }
      if (criteria.screenPreference == ScreenPreference.noScreen &&
          !(book.format == BookFormat.physical || book.format == BookFormat.audiobook)) {
        continue;
      }
      if (criteria.preferredFormat != null && book.format != criteria.preferredFormat) {
        continue;
      }

      final matched = <String>[];
      double score = 0;
      final different = criteria.somethingDifferent;

      // --- Continuity ---
      if (book.status == BookStatus.reading || book.status == BookStatus.rereading) {
        if (criteria.continuityPreference == ContinuityPreference.continueExisting) {
          score += _Weights.continuityStrong;
          matched.add('picks up where you left off');
        } else {
          score += _Weights.continuitySoft;
          matched.add('you already have this in progress');
        }
      }

      // --- Mood (suppressed for "something different") ---
      if (!different && criteria.mood != null) {
        final hasMoodTag = candidate.tags.any(
          (t) => t.kind == TagKind.mood && t.name.toLowerCase() == criteria.mood!.label.toLowerCase(),
        );
        if (hasMoodTag) {
          score += _Weights.moodMatch;
          matched.add('matches your ${criteria.mood!.label.toLowerCase()} mood');
        }
      }

      // --- Time: only rewards books that actually fit in one sitting;
      // longer books are always compatible with any slot (you just read
      // a portion), so they're neutral here rather than penalized. ---
      if (criteria.availableTime != null) {
        final estimated = _estimatedTotalMinutes(book);
        if (estimated != null) {
          final maxMinutes = _timeRangeMax(criteria.availableTime!);
          if (estimated <= maxMinutes) {
            score += _Weights.timeMatch;
            matched.add('fits in the time you have');
          }
        }
      }

      // --- Purpose (heuristic mapping via mood tags / status / favorite) ---
      if (criteria.purpose != null) {
        final purposeResult = _purposeMatch(criteria.purpose!, book, candidate.tags);
        if (purposeResult != null) {
          score += _Weights.purposeMatch;
          matched.add(purposeResult);
        }
      }

      // --- Fiction/nonfiction: only acts when a book has an explicit,
      // unambiguous genre tag saying so. Untagged books are never
      // penalized for a preference we can't verify. ---
      if (criteria.fictionPreference != null && criteria.fictionPreference != FictionPreference.either) {
        final wantsFiction = criteria.fictionPreference == FictionPreference.fiction;
        final hasFictionTag = candidate.tags.any((t) => t.kind == TagKind.genre && t.name.toLowerCase() == 'fiction');
        final hasNonfictionTag =
            candidate.tags.any((t) => t.kind == TagKind.genre && t.name.toLowerCase() == 'nonfiction');
        if (wantsFiction && hasFictionTag) {
          score += _Weights.purposeMatch;
          matched.add('fiction, as requested');
        } else if (!wantsFiction && hasNonfictionTag) {
          score += _Weights.purposeMatch;
          matched.add('nonfiction, as requested');
        }
      }

      // --- Difficulty vs energy ---
      if (criteria.energy != null && book.difficulty != null) {
        if (_difficultyFitsEnergy(book.difficulty!, criteria.energy!)) {
          score += _Weights.energyFit;
          matched.add('a good match for your energy right now');
        }
      }

      // --- Personal preference (suppressed for "something different" —
      // the whole point is to surface something other than the usual). ---
      if (!different) {
        if (book.favorite) {
          score += _Weights.favorite;
          matched.add("it's one of your favorites");
        }
        if (book.rating != null) {
          score += (book.rating! / 5.0) * _Weights.personalRating;
        }
      }

      final wasRecent = recentBookIds.contains(book.id);

      // --- Recency penalty ---
      if (wasRecent) {
        score += _Weights.recentPenalty;
      }

      // --- Diversity bonus: the complement of the recency penalty.
      // Amplified under "something different" so it dominates the score. ---
      if (!wasRecent) {
        final diversityWeight = different ? _Weights.diversityBoosted : _Weights.diversityBase;
        score += diversityWeight;
        if (different) matched.add("something you haven't been shown recently");
      }

      scored.add(_ScoredCandidate(candidate: candidate, score: score, matchedFactors: matched));
    }

    if (scored.isEmpty) return null;

    scored.sort((a, b) {
      final cmp = b.score.compareTo(a.score);
      if (cmp != 0) return cmp;
      return a.candidate.book.id.compareTo(b.candidate.book.id); // deterministic tie-break
    });

    return _buildResult(scored.first, criteria);
  }

  /// A fuller, multi-line breakdown for a "Why this?" screen.
  String explain(RecommendationResult result) {
    final buffer = StringBuffer(result.reason);
    if (result.matchedFactors.isNotEmpty) {
      buffer.writeln();
      buffer.writeln();
      buffer.writeln('What mattered:');
      for (final factor in result.matchedFactors) {
        buffer.writeln('• $factor');
      }
    }
    return buffer.toString();
  }

  /// Deliberately modest: only the two feedback types with an unambiguous,
  /// honest mapping onto a stored preference actually change anything.
  UserPreferences updatePreferencesFromFeedback(UserPreferences current, RecommendationFeedbackType feedback) {
    switch (feedback) {
      case RecommendationFeedbackType.tooDifficult:
        final stepped = switch (current.difficultyPreference) {
          'challenging' => 'moderate',
          'moderate' => 'easy',
          _ => current.difficultyPreference,
        };
        return current.copyWith(difficultyPreference: stepped);
      case RecommendationFeedbackType.tooLong:
        final reduced = (current.typicalSessionMinutes * 0.85).round();
        return current.copyWith(typicalSessionMinutes: reduced < 10 ? 10 : reduced);
      default:
        return current;
    }
  }

  RecommendationResult _buildResult(_ScoredCandidate scored, RecommendationCriteria criteria) {
    final book = scored.candidate.book;
    final confidence = scored.score >= 60
        ? ConfidenceLabel.strong
        : scored.score >= 25
            ? ConfidenceLabel.good
            : ConfidenceLabel.exploratory;
    final suggested = criteria.availableTime != null
        ? _timeRangeMax(criteria.availableTime!).clamp(5, 120)
        : (_estimatedTotalMinutes(book) ?? 30);

    return RecommendationResult(
      book: book,
      reason: _reasonSentence(scored.matchedFactors, criteria),
      matchedFactors: scored.matchedFactors,
      excludedFactors: const [],
      confidenceLabel: confidence,
      suggestedSessionMinutes: suggested,
      score: scored.score,
    );
  }

  String _reasonSentence(List<String> factors, RecommendationCriteria criteria) {
    if (factors.isEmpty) {
      return criteria.somethingDifferent
          ? 'A change of pace from your usual picks.'
          : 'A solid option from your collection right now.';
    }
    final joined = factors.length == 1
        ? factors.first
        : '${factors.sublist(0, factors.length - 1).join(', ')} and ${factors.last}';
    return 'This fits because it $joined.';
  }

  String? _purposeMatch(ReadingPurpose purpose, Book book, List<Tag> tags) {
    bool hasMood(ReadingMood mood) =>
        tags.any((t) => t.kind == TagKind.mood && t.name.toLowerCase() == mood.label.toLowerCase());

    return switch (purpose) {
      ReadingPurpose.relax =>
        (hasMood(ReadingMood.calm) || hasMood(ReadingMood.comforted)) ? 'good for relaxing' : null,
      ReadingPurpose.escape => hasMood(ReadingMood.escapist) ? 'a good escape' : null,
      ReadingPurpose.reflect => hasMood(ReadingMood.reflective) ? 'suits a reflective mood' : null,
      ReadingPurpose.finishSomething =>
        book.status == BookStatus.reading ? 'already underway — a good one to finish' : null,
      ReadingPurpose.readSomethingBeautiful =>
        (book.favorite || (book.rating ?? 0) >= 4) ? 'one you rate highly' : null,
      ReadingPurpose.learn ||
      ReadingPurpose.buildSkill ||
      ReadingPurpose.exploreNewSubject ||
      ReadingPurpose.prepareForProject =>
        (hasMood(ReadingMood.motivated) || hasMood(ReadingMood.focused) || hasMood(ReadingMood.challenged))
            ? "matches what you're trying to do"
            : null,
    };
  }

  bool _difficultyFitsEnergy(BookDifficulty difficulty, EnergyLevel energy) {
    return switch ((energy, difficulty)) {
      (EnergyLevel.low, BookDifficulty.easy) => true,
      (EnergyLevel.medium, BookDifficulty.easy) => true,
      (EnergyLevel.medium, BookDifficulty.moderate) => true,
      (EnergyLevel.high, _) => true,
      _ => false,
    };
  }

  int? _estimatedTotalMinutes(Book book) {
    if (book.estimatedReadingMinutes != null) return book.estimatedReadingMinutes;
    if (book.pageCount != null) return (book.pageCount! * 1.5).round();
    return null;
  }

  int _timeRangeMax(AvailableTime time) => switch (time) {
        AvailableTime.fiveToFifteen => 15,
        AvailableTime.fifteenToThirty => 30,
        AvailableTime.thirtyToSixty => 60,
        AvailableTime.oneToTwoHours => 120,
        AvailableTime.openEnded => 100000,
      };
}
