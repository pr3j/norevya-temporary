import 'package:drift/drift.dart';
import 'package:norevya/data/local/database/norevya_database.dart';
import 'package:norevya/data/local/database/tables/authors_table.dart';
import 'package:norevya/data/local/database/tables/book_authors_table.dart';
import 'package:norevya/data/local/database/tables/book_collections_table.dart';
import 'package:norevya/data/local/database/tables/books_table.dart';
import 'package:uuid/uuid.dart';

part 'book_dao.g.dart';

@DriftAccessor(tables: [BooksTable, AuthorsTable, BookAuthorsTable, BookCollectionsTable])
class BookDao extends DatabaseAccessor<NorevyaDatabase> with _$BookDaoMixin {
  BookDao(super.db);

  Stream<List<BookRow>> watchAllBooks({String? searchQuery}) {
    final query = select(booksTable)..orderBy([(t) => OrderingTerm.desc(t.dateAdded)]);
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      query.where((t) => t.title.contains(searchQuery.trim()));
    }
    return query.watch();
  }

  Stream<BookRow?> watchBookById(String id) {
    return (select(booksTable)..where((t) => t.id.equals(id))).watchSingleOrNull();
  }

  Future<BookRow?> getBookById(String id) {
    return (select(booksTable)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Stream<List<BookRow>> watchBooksInCollection(String collectionId) {
    final query = select(booksTable).join([
      innerJoin(bookCollectionsTable, bookCollectionsTable.bookId.equalsExp(booksTable.id)),
    ])
      ..where(bookCollectionsTable.collectionId.equals(collectionId))
      ..orderBy([OrderingTerm.desc(booksTable.dateAdded)]);
    return query.watch().map((rows) => rows.map((r) => r.readTable(booksTable)).toList());
  }

  Future<List<AuthorRow>> authorsForBook(String bookId) async {
    final query = select(authorsTable).join([
      innerJoin(bookAuthorsTable, bookAuthorsTable.authorId.equalsExp(authorsTable.id)),
    ])
      ..where(bookAuthorsTable.bookId.equals(bookId));
    final rows = await query.get();
    return rows.map((row) => row.readTable(authorsTable)).toList();
  }

  /// Upserts the book row and replaces its author links in one transaction.
  /// Authors are matched by exact name or created on the fly.
  Future<void> upsertBook(BooksTableCompanion companion, List<String> authorNames) async {
    await transaction(() async {
      await into(booksTable).insertOnConflictUpdate(companion);
      final bookId = companion.id.value;
      await (delete(bookAuthorsTable)..where((t) => t.bookId.equals(bookId))).go();
      for (final name in authorNames) {
        final trimmed = name.trim();
        if (trimmed.isEmpty) continue;
        final authorId = await _findOrCreateAuthor(trimmed);
        await into(bookAuthorsTable).insertOnConflictUpdate(
          BookAuthorsTableCompanion.insert(bookId: bookId, authorId: authorId),
        );
      }
    });
  }

  Future<String> _findOrCreateAuthor(String name) async {
    final existing = await (select(authorsTable)..where((t) => t.name.equals(name))).getSingleOrNull();
    if (existing != null) return existing.id;
    final newId = const Uuid().v4();
    await into(authorsTable).insertOnConflictUpdate(AuthorsTableCompanion.insert(id: newId, name: name));
    return newId;
  }

  Future<void> deleteBook(String id) async {
    await transaction(() async {
      await (delete(bookAuthorsTable)..where((t) => t.bookId.equals(id))).go();
      await (delete(booksTable)..where((t) => t.id.equals(id))).go();
    });
  }
}
