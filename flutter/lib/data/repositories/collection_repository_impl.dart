import 'package:norevya/core/errors/failure.dart';
import 'package:norevya/core/result/result.dart';
import 'package:norevya/data/local/database/daos/collection_dao.dart';
import 'package:norevya/data/mappers/collection_mapper.dart';
import 'package:norevya/domain/entities/collection.dart';
import 'package:norevya/domain/repositories/collection_repository.dart';

class CollectionRepositoryImpl implements CollectionRepository {
  CollectionRepositoryImpl(this._dao);
  final CollectionDao _dao;

  @override
  Stream<List<Collection>> watchAll() =>
      _dao.watchAllCollections().map((rows) => rows.map(collectionFromRow).toList());

  @override
  Stream<List<Collection>> watchForBook(String bookId) =>
      _dao.watchCollectionsForBook(bookId).map((rows) => rows.map(collectionFromRow).toList());

  @override
  Future<Result<Collection>> create(String name, {String? description}) async {
    try {
      final row = await _dao.createCollection(name.trim(), description: description);
      return Success(collectionFromRow(row));
    } catch (e) {
      return ResultError(DatabaseFailure('Could not create this collection', cause: e));
    }
  }

  @override
  Future<Result<void>> setForBook(String bookId, List<String> collectionIds) async {
    try {
      await _dao.setCollectionsForBook(bookId, collectionIds);
      return const Success(null);
    } catch (e) {
      return ResultError(DatabaseFailure('Could not update collections', cause: e));
    }
  }

  @override
  Future<Result<void>> deleteCollection(String id) async {
    try {
      await _dao.deleteCollection(id);
      return const Success(null);
    } catch (e) {
      return ResultError(DatabaseFailure('Could not delete this collection', cause: e));
    }
  }
}
