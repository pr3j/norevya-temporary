import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:norevya/domain/entities/book.dart';
import 'package:norevya/domain/entities/tag.dart';

part 'recommendation_candidate.freezed.dart';

/// Bundles a book with its tags so the (pure, DB-free) recommendation
/// engine can score mood/genre matches without knowing the database exists.
/// Assembled by RecommendationRepositoryImpl before calling the engine.
@freezed
class RecommendationCandidate with _$RecommendationCandidate {
  const factory RecommendationCandidate({
    required Book book,
    required List<Tag> tags,
  }) = _RecommendationCandidate;
}
