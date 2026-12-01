import 'package:norevya/core/result/result.dart';
import 'package:norevya/domain/entities/recommendation_feedback.dart';
import 'package:norevya/domain/services/recommendation/recommendation_criteria.dart';
import 'package:norevya/domain/services/recommendation/recommendation_result.dart';

/// Ties a pure engine result to the persisted event id it was logged
/// under, so feedback can be attributed to a specific recommendation.
class RecommendationOutcome {
  const RecommendationOutcome({required this.result, required this.eventId});
  final RecommendationResult result;
  final String eventId;
}

abstract interface class RecommendationRepository {
  Future<RecommendationOutcome?> recommend(RecommendationCriteria criteria);
  Future<Result<void>> recordFeedback({required String eventId, required RecommendationFeedbackType feedback});
}
