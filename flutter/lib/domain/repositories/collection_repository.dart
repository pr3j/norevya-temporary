import 'package:norevya/core/result/result.dart';
import 'package:norevya/domain/entities/collection.dart';

abstract interface class CollectionRepository {
  Stream<List<Collection>> watchAll();
  Stream<List<Collection>> watchForBook(String bookId);
  Future<Result<Collection>> create(String name, {String? description});
  Future<Result<void>> setForBook(String bookId, List<String> collectionIds);
  Future<Result<void>> deleteCollection(String id);
}
