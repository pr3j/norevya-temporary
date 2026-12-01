import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:norevya/domain/services/recommendation/recommendation_result.dart';

part 'recommendation_event.freezed.dart';

/// A persisted record of a recommendation the engine actually produced —
/// drives the "recently recommended" penalty on future runs and gives the
/// user an honest audit trail of what they were shown and why.
@freezed
class RecommendationEvent with _$RecommendationEvent {
  const factory RecommendationEvent({
    required String id,
    required String bookId,
    required DateTime timestamp,
    required String criteriaSnapshot,
    required ConfidenceLabel confidenceLabel,
  }) = _RecommendationEvent;
}
