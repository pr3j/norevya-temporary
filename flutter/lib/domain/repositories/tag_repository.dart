import 'package:norevya/core/result/result.dart';
import 'package:norevya/domain/entities/tag.dart';

abstract interface class TagRepository {
  Stream<List<Tag>> watchAll();
  Stream<List<Tag>> watchForBook(String bookId);
  Future<List<Tag>> getForBook(String bookId);
  Future<Result<Tag>> findOrCreate(String name, TagKind kind);
  Future<Result<void>> setForBook(String bookId, List<String> tagIds);
  Future<Result<void>> deleteTag(String id);
}
