import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:norevya/domain/entities/book.dart';

part 'recommendation_result.freezed.dart';

enum ConfidenceLabel { strong, good, exploratory }

extension ConfidenceLabelText on ConfidenceLabel {
  String get label => switch (this) {
        ConfidenceLabel.strong => 'Strong match',
        ConfidenceLabel.good => 'Good match',
        ConfidenceLabel.exploratory => 'Worth exploring',
      };
}

@freezed
class RecommendationResult with _$RecommendationResult {
  const factory RecommendationResult({
    required Book book,
    required String reason,
    required List<String> matchedFactors,
    required List<String> excludedFactors,
    required ConfidenceLabel confidenceLabel,
    required int suggestedSessionMinutes,
    required double score,
  }) = _RecommendationResult;
}
