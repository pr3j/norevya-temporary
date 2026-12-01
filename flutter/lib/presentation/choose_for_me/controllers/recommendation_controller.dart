import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:norevya/domain/entities/recommendation_feedback.dart';
import 'package:norevya/domain/repositories/recommendation_repository.dart';
import 'package:norevya/domain/services/recommendation/recommendation_criteria.dart';
import 'package:norevya/providers/repository_providers.dart';

part 'recommendation_controller.g.dart';

@riverpod
class RecommendationController extends _$RecommendationController {
  RecommendationCriteria? _lastCriteria;

  @override
  FutureOr<RecommendationOutcome?> build() => null;

  Future<void> findRecommendation(RecommendationCriteria criteria) async {
    _lastCriteria = criteria;
    state = const AsyncLoading();
    try {
      final outcome = await ref.read(recommendationRepositoryProvider).recommend(criteria);
      state = AsyncData(outcome);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> pickAnother() async {
    final criteria = _lastCriteria;
    if (criteria == null) return;
    await findRecommendation(criteria);
  }

  Future<void> recordFeedback(RecommendationFeedbackType feedback) async {
    final current = state.value;
    if (current == null) return;
    await ref.read(recommendationRepositoryProvider).recordFeedback(eventId: current.eventId, feedback: feedback);
  }
}
