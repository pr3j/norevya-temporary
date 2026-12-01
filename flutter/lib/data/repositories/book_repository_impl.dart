import 'package:norevya/core/errors/failure.dart';
import 'package:norevya/core/result/result.dart';
import 'package:norevya/data/local/database/daos/book_dao.dart';
import 'package:norevya/data/mappers/book_mapper.dart';
import 'package:norevya/domain/entities/book.dart';
import 'package:norevya/domain/repositories/book_repository.dart';

class BookRepositoryImpl implements BookRepository {
  BookRepositoryImpl(this._dao);
  final BookDao _dao;

  @override
  Stream<List<Book>> watchAll({String? searchQuery}) {
    return _dao.watchAllBooks(searchQuery: searchQuery).asyncMap(_hydrateAll);
  }

  @override
  Stream<Book?> watchById(String id) {
    return _dao.watchBookById(id).asyncMap((row) async {
      if (row == null) return null;
      final authors = await _dao.authorsForBook(id);
      return bookFromRow(row, authors.map((a) => a.name).toList());
    });
  }

  @override
  Future<Book?> getById(String id) async {
    final row = await _dao.getBookById(id);
    if (row == null) return null;
    final authors = await _dao.authorsForBook(id);
    return bookFromRow(row, authors.map((a) => a.name).toList());
  }

  @override
  Stream<List<Book>> watchInCollection(String collectionId) {
    return _dao.watchBooksInCollection(collectionId).asyncMap(_hydrateAll);
  }

  Future<List<Book>> _hydrateAll(List<BookRow> rows) async {
    final books = <Book>[];
    for (final row in rows) {
      final authors = await _dao.authorsForBook(row.id);
      books.add(bookFromRow(row, authors.map((a) => a.name).toList()));
    }
    return books;
  }

  @override
  Future<Result<void>> addBook(Book book) => _save(book);

  @override
  Future<Result<void>> updateBook(Book book) => _save(book);

  Future<Result<void>> _save(Book book) async {
    try {
      await _dao.upsertBook(bookToCompanion(book), book.authors);
      return const Success(null);
    } catch (e) {
      return ResultError(DatabaseFailure('Could not save this book', cause: e));
    }
  }

  @override
  Future<Result<void>> deleteBook(String id) async {
    try {
      await _dao.deleteBook(id);
      return const Success(null);
    } catch (e) {
      return ResultError(DatabaseFailure('Could not delete this book', cause: e));
    }
  }
}
