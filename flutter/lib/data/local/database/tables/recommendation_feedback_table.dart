import 'package:drift/drift.dart';
import 'package:norevya/data/local/database/tables/recommendation_events_table.dart';

@DataClassName('RecommendationFeedbackRow')
class RecommendationFeedbackTable extends Table {
  TextColumn get id => text()();
  TextColumn get eventId => text().references(RecommendationEventsTable, #id)();
  TextColumn get feedbackType => text()();
  DateTimeColumn get timestamp => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
