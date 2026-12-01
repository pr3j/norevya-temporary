import 'package:norevya/data/local/database/norevya_database.dart';
import 'package:norevya/domain/entities/collection.dart';

Collection collectionFromRow(CollectionRow row) => Collection(
      id: row.id,
      name: row.name,
      description: row.description,
      icon: row.icon,
      createdAt: row.createdAt,
    );
