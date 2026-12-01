import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_preferences.freezed.dart';
part 'user_preferences.g.dart';

@freezed
class UserPreferences with _$UserPreferences {
  const factory UserPreferences({
    String? displayName,
    @Default('en') String preferredLanguage,
    @Default(<String>[]) List<String> readingLanguages,
    @Default(<String>[]) List<String> preferredGenres,
    @Default(<String>[]) List<String> preferredFormats,
    @Default(<String>[]) List<String> moodPreferences,
    @Default(30) int typicalSessionMinutes,
    @Default('any') String difficultyPreference,
    @Default(0.4) double recommendationDiversity,
    @Default(1) int booksPerRecommendationResult,
    String? timeZone,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _UserPreferences;

  factory UserPreferences.fromJson(Map<String, dynamic> json) => _$UserPreferencesFromJson(json);
}
