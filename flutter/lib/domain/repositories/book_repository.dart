import 'package:norevya/core/result/result.dart';
import 'package:norevya/domain/entities/book.dart';

abstract interface class BookRepository {
  Stream<List<Book>> watchAll({String? searchQuery});
  Stream<Book?> watchById(String id);
  Future<Book?> getById(String id);
  Stream<List<Book>> watchInCollection(String collectionId);
  Future<Result<void>> addBook(Book book);
  Future<Result<void>> updateBook(Book book);
  Future<Result<void>> deleteBook(String id);
}
