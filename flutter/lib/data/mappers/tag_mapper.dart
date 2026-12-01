import 'package:norevya/data/local/database/norevya_database.dart';
import 'package:norevya/domain/entities/tag.dart';

Tag tagFromRow(TagRow row) => Tag(id: row.id, name: row.name, kind: TagKind.values.byName(row.kind));
