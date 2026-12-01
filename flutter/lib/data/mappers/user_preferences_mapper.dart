import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:norevya/data/local/database/daos/user_preferences_dao.dart' show kDefaultPreferencesId;
import 'package:norevya/data/local/database/norevya_database.dart';
import 'package:norevya/data/local/database/tables/user_preferences_table.dart';
import 'package:norevya/domain/entities/user_preferences.dart';

UserPreferences userPreferencesFromRow(UserPreferencesRow row) {
  return UserPreferences(
    displayName: row.displayName,
    preferredLanguage: row.preferredLanguage,
    readingLanguages: _decodeList(row.readingLanguages),
    preferredGenres: _decodeList(row.preferredGenres),
    preferredFormats: _decodeList(row.preferredFormats),
    moodPreferences: _decodeList(row.moodPreferences),
    typicalSessionMinutes: row.typicalSessionMinutes,
    difficultyPreference: row.difficultyPreference,
    recommendationDiversity: row.recommendationDiversity,
    booksPerRecommendationResult: row.booksPerRecommendationResult,
    timeZone: row.timeZone,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  );
}

UserPreferencesTableCompanion userPreferencesToCompanion(UserPreferences prefs) {
  return UserPreferencesTableCompanion(
    id: const Value(kDefaultPreferencesId),
    displayName: Value(prefs.displayName),
    preferredLanguage: Value(prefs.preferredLanguage),
    readingLanguages: Value(_encodeList(prefs.readingLanguages)),
    preferredGenres: Value(_encodeList(prefs.preferredGenres)),
    preferredFormats: Value(_encodeList(prefs.preferredFormats)),
    moodPreferences: Value(_encodeList(prefs.moodPreferences)),
    typicalSessionMinutes: Value(prefs.typicalSessionMinutes),
    difficultyPreference: Value(prefs.difficultyPreference),
    recommendationDiversity: Value(prefs.recommendationDiversity),
    booksPerRecommendationResult: Value(prefs.booksPerRecommendationResult),
    timeZone: Value(prefs.timeZone),
    updatedAt: Value(DateTime.now()),
  );
}

List<String> _decodeList(String? raw) {
  if (raw == null || raw.isEmpty) return const [];
  return (jsonDecode(raw) as List).map((e) => e as String).toList();
}

String _encodeList(List<String> value) => jsonEncode(value);
