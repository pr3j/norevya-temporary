import 'package:drift/drift.dart';
import 'package:norevya/data/local/database/norevya_database.dart';
import 'package:norevya/data/local/database/tables/recommendation_events_table.dart';
import 'package:norevya/data/local/database/tables/recommendation_feedback_table.dart';

part 'recommendation_dao.g.dart';

@DriftAccessor(tables: [RecommendationEventsTable, RecommendationFeedbackTable])
class RecommendationDao extends DatabaseAccessor<NorevyaDatabase> with _$RecommendationDaoMixin {
  RecommendationDao(super.db);

  Future<List<RecommendationEventRow>> recentEvents({int limit = 10}) {
    return (select(recommendationEventsTable)
          ..orderBy([(t) => OrderingTerm.desc(t.timestamp)])
          ..limit(limit))
        .get();
  }

  Future<void> insertEvent(RecommendationEventsTableCompanion companion) {
    return into(recommendationEventsTable).insertOnConflictUpdate(companion);
  }

  Future<void> insertFeedback(RecommendationFeedbackTableCompanion companion) {
    return into(recommendationFeedbackTable).insertOnConflictUpdate(companion);
  }
}
