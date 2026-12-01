import 'package:norevya/data/local/database/norevya_database.dart';
import 'package:norevya/domain/entities/resource.dart';

Resource resourceFromRow(ResourceRow row) {
  return Resource(
    id: row.id,
    title: row.title,
    url: row.url,
    type: ResourceType.values.byName(row.type),
    description: row.description,
    creator: row.creator,
    sourceLabel: ResourceSourceLabel.values.byName(row.sourceLabel),
    completed: row.completed,
    notes: row.notes,
    dateSaved: row.dateSaved,
  );
}
