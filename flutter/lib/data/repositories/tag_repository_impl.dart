import 'package:norevya/core/errors/failure.dart';
import 'package:norevya/core/result/result.dart';
import 'package:norevya/data/local/database/daos/tag_dao.dart';
import 'package:norevya/data/mappers/tag_mapper.dart';
import 'package:norevya/domain/entities/tag.dart';
import 'package:norevya/domain/repositories/tag_repository.dart';

class TagRepositoryImpl implements TagRepository {
  TagRepositoryImpl(this._dao);
  final TagDao _dao;

  @override
  Stream<List<Tag>> watchAll() => _dao.watchAllTags().map((rows) => rows.map(tagFromRow).toList());

  @override
  Stream<List<Tag>> watchForBook(String bookId) =>
      _dao.watchTagsForBook(bookId).map((rows) => rows.map(tagFromRow).toList());

  @override
  Future<List<Tag>> getForBook(String bookId) async {
    final rows = await _dao.getTagsForBook(bookId);
    return rows.map(tagFromRow).toList();
  }

  @override
  Future<Result<Tag>> findOrCreate(String name, TagKind kind) async {
    try {
      final row = await _dao.findOrCreateTag(name.trim(), kind.name);
      return Success(tagFromRow(row));
    } catch (e) {
      return ResultError(DatabaseFailure('Could not save this tag', cause: e));
    }
  }

  @override
  Future<Result<void>> setForBook(String bookId, List<String> tagIds) async {
    try {
      await _dao.setTagsForBook(bookId, tagIds);
      return const Success(null);
    } catch (e) {
      return ResultError(DatabaseFailure('Could not update tags', cause: e));
    }
  }

  @override
  Future<Result<void>> deleteTag(String id) async {
    try {
      await _dao.deleteTag(id);
      return const Success(null);
    } catch (e) {
      return ResultError(DatabaseFailure('Could not delete this tag', cause: e));
    }
  }
}
