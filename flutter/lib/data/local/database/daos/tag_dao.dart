import 'package:drift/drift.dart';
import 'package:norevya/data/local/database/norevya_database.dart';
import 'package:norevya/data/local/database/tables/book_tags_table.dart';
import 'package:norevya/data/local/database/tables/tags_table.dart';
import 'package:uuid/uuid.dart';

part 'tag_dao.g.dart';

@DriftAccessor(tables: [TagsTable, BookTagsTable])
class TagDao extends DatabaseAccessor<NorevyaDatabase> with _$TagDaoMixin {
  TagDao(super.db);

  Stream<List<TagRow>> watchAllTags() {
    return (select(tagsTable)..orderBy([(t) => OrderingTerm.asc(t.name)])).watch();
  }

  Stream<List<TagRow>> watchTagsForBook(String bookId) {
    final query = select(tagsTable).join([
      innerJoin(bookTagsTable, bookTagsTable.tagId.equalsExp(tagsTable.id)),
    ])
      ..where(bookTagsTable.bookId.equals(bookId));
    return query.watch().map((rows) => rows.map((r) => r.readTable(tagsTable)).toList());
  }

  Future<List<TagRow>> getTagsForBook(String bookId) async {
    final query = select(tagsTable).join([
      innerJoin(bookTagsTable, bookTagsTable.tagId.equalsExp(tagsTable.id)),
    ])
      ..where(bookTagsTable.bookId.equals(bookId));
    final rows = await query.get();
    return rows.map((r) => r.readTable(tagsTable)).toList();
  }

  Future<TagRow> findOrCreateTag(String name, String kind) async {
    final existing =
        await (select(tagsTable)..where((t) => t.name.equals(name) & t.kind.equals(kind))).getSingleOrNull();
    if (existing != null) return existing;
    final id = const Uuid().v4();
    await into(tagsTable).insertOnConflictUpdate(TagsTableCompanion.insert(id: id, name: name, kind: Value(kind)));
    return (select(tagsTable)..where((t) => t.id.equals(id))).getSingle();
  }

  Future<void> setTagsForBook(String bookId, List<String> tagIds) async {
    await transaction(() async {
      await (delete(bookTagsTable)..where((t) => t.bookId.equals(bookId))).go();
      for (final tagId in tagIds) {
        await into(bookTagsTable).insertOnConflictUpdate(BookTagsTableCompanion.insert(bookId: bookId, tagId: tagId));
      }
    });
  }

  Future<void> deleteTag(String id) async {
    await transaction(() async {
      await (delete(bookTagsTable)..where((t) => t.tagId.equals(id))).go();
      await (delete(tagsTable)..where((t) => t.id.equals(id))).go();
    });
  }
}
