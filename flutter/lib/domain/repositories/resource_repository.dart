import 'package:norevya/core/result/result.dart';
import 'package:norevya/domain/entities/resource.dart';

abstract interface class ResourceRepository {
  Stream<List<Resource>> watchForGoal(String goalId);
  Future<Result<void>> create({
    required String title,
    required String url,
    required ResourceType type,
    String? description,
    String? creator,
    String? learningGoalId,
    String? bookId,
  });
  Future<Result<void>> setCompleted(String resourceId, bool completed);
  Future<Result<void>> delete(String id);
}
