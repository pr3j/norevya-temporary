import 'package:freezed_annotation/freezed_annotation.dart';

part 'recommendation_feedback.freezed.dart';

enum RecommendationFeedbackType {
  goodChoice,
  notNow,
  tooDifficult,
  tooLong,
  wrongMood,
  alreadyRead,
  wantMoreLikeThis,
  wantSomethingDifferent,
}

extension RecommendationFeedbackTypeLabel on RecommendationFeedbackType {
  String get label => switch (this) {
        RecommendationFeedbackType.goodChoice => 'Good choice',
        RecommendationFeedbackType.notNow => 'Not now',
        RecommendationFeedbackType.tooDifficult => 'Too difficult',
        RecommendationFeedbackType.tooLong => 'Too long',
        RecommendationFeedbackType.wrongMood => 'Wrong mood',
        RecommendationFeedbackType.alreadyRead => 'Already read this',
        RecommendationFeedbackType.wantMoreLikeThis => 'More like this',
        RecommendationFeedbackType.wantSomethingDifferent => 'Something different',
      };
}

@freezed
class RecommendationFeedbackRecord with _$RecommendationFeedbackRecord {
  const factory RecommendationFeedbackRecord({
    required String id,
    required String eventId,
    required RecommendationFeedbackType feedbackType,
    required DateTime timestamp,
  }) = _RecommendationFeedbackRecord;
}
