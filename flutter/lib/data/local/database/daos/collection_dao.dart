import 'package:drift/drift.dart';
import 'package:norevya/data/local/database/norevya_database.dart';
import 'package:norevya/data/local/database/tables/book_collections_table.dart';
import 'package:norevya/data/local/database/tables/collections_table.dart';
import 'package:uuid/uuid.dart';

part 'collection_dao.g.dart';

@DriftAccessor(tables: [CollectionsTable, BookCollectionsTable])
class CollectionDao extends DatabaseAccessor<NorevyaDatabase> with _$CollectionDaoMixin {
  CollectionDao(super.db);

  Stream<List<CollectionRow>> watchAllCollections() {
    return (select(collectionsTable)..orderBy([(t) => OrderingTerm.asc(t.name)])).watch();
  }

  Stream<List<CollectionRow>> watchCollectionsForBook(String bookId) {
    final query = select(collectionsTable).join([
      innerJoin(bookCollectionsTable, bookCollectionsTable.collectionId.equalsExp(collectionsTable.id)),
    ])
      ..where(bookCollectionsTable.bookId.equals(bookId));
    return query.watch().map((rows) => rows.map((r) => r.readTable(collectionsTable)).toList());
  }

  Future<CollectionRow> createCollection(String name, {String? description}) async {
    final id = const Uuid().v4();
    await into(collectionsTable).insertOnConflictUpdate(
      CollectionsTableCompanion.insert(
        id: id,
        name: name,
        description: Value(description),
        createdAt: DateTime.now(),
      ),
    );
    return (select(collectionsTable)..where((t) => t.id.equals(id))).getSingle();
  }

  Future<void> setCollectionsForBook(String bookId, List<String> collectionIds) async {
    await transaction(() async {
      await (delete(bookCollectionsTable)..where((t) => t.bookId.equals(bookId))).go();
      for (final collectionId in collectionIds) {
        await into(bookCollectionsTable).insertOnConflictUpdate(
          BookCollectionsTableCompanion.insert(bookId: bookId, collectionId: collectionId),
        );
      }
    });
  }

  Future<void> deleteCollection(String id) async {
    await transaction(() async {
      await (delete(bookCollectionsTable)..where((t) => t.collectionId.equals(id))).go();
      await (delete(collectionsTable)..where((t) => t.id.equals(id))).go();
    });
  }
}
