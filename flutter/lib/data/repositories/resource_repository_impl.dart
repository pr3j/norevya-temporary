import 'package:norevya/core/errors/failure.dart';
import 'package:norevya/core/result/result.dart';
import 'package:norevya/data/local/database/daos/resource_dao.dart';
import 'package:norevya/data/mappers/resource_mapper.dart';
import 'package:norevya/domain/entities/resource.dart';
import 'package:norevya/domain/repositories/resource_repository.dart';

class ResourceRepositoryImpl implements ResourceRepository {
  ResourceRepositoryImpl(this._dao);
  final ResourceDao _dao;

  @override
  Stream<List<Resource>> watchForGoal(String goalId) {
    return _dao.watchResourcesForGoal(goalId).map((rows) => rows.map(resourceFromRow).toList());
  }

  @override
  Future<Result<void>> create({
    required String title,
    required String url,
    required ResourceType type,
    String? description,
    String? creator,
    String? learningGoalId,
    String? bookId,
  }) async {
    try {
      await _dao.createResource(
        title: title,
        url: url,
        type: type.name,
        description: description,
        creator: creator,
        learningGoalId: learningGoalId,
        bookId: bookId,
      );
      return const Success(null);
    } catch (e) {
      return ResultError(DatabaseFailure('Could not save this resource', cause: e));
    }
  }

  @override
  Future<Result<void>> setCompleted(String resourceId, bool completed) async {
    try {
      await _dao.setCompleted(resourceId, completed);
      return const Success(null);
    } catch (e) {
      return ResultError(DatabaseFailure('Could not update this resource', cause: e));
    }
  }

  @override
  Future<Result<void>> delete(String id) async {
    try {
      await _dao.deleteResource(id);
      return const Success(null);
    } catch (e) {
      return ResultError(DatabaseFailure('Could not delete this resource', cause: e));
    }
  }
}
