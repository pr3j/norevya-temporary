import 'package:norevya/data/local/database/norevya_database.dart';
import 'package:norevya/domain/entities/recommendation_event.dart';
import 'package:norevya/domain/services/recommendation/recommendation_result.dart';

RecommendationEvent recommendationEventFromRow(RecommendationEventRow row) {
  return RecommendationEvent(
    id: row.id,
    bookId: row.bookId,
    timestamp: row.timestamp,
    criteriaSnapshot: row.criteriaSnapshot,
    confidenceLabel: ConfidenceLabel.values.byName(row.confidenceLabel),
  );
}
