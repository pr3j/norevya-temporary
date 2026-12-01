import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:norevya/domain/entities/book.dart';
import 'package:norevya/domain/entities/mood.dart';

part 'recommendation_criteria.freezed.dart';

enum EnergyLevel { low, medium, high }

extension EnergyLevelLabel on EnergyLevel {
  String get label => switch (this) {
        EnergyLevel.low => 'Low',
        EnergyLevel.medium => 'Medium',
        EnergyLevel.high => 'High',
      };
}

enum AvailableTime { fiveToFifteen, fifteenToThirty, thirtyToSixty, oneToTwoHours, openEnded }

extension AvailableTimeLabel on AvailableTime {
  String get label => switch (this) {
        AvailableTime.fiveToFifteen => '5–15 min',
        AvailableTime.fifteenToThirty => '15–30 min',
        AvailableTime.thirtyToSixty => '30–60 min',
        AvailableTime.oneToTwoHours => '1–2 hours',
        AvailableTime.openEnded => 'Open-ended',
      };
}

enum ReadingPurpose {
  relax,
  learn,
  escape,
  reflect,
  buildSkill,
  finishSomething,
  exploreNewSubject,
  readSomethingBeautiful,
  prepareForProject,
}

extension ReadingPurposeLabel on ReadingPurpose {
  String get label => switch (this) {
        ReadingPurpose.relax => 'Relax',
        ReadingPurpose.learn => 'Learn',
        ReadingPurpose.escape => 'Escape',
        ReadingPurpose.reflect => 'Reflect',
        ReadingPurpose.buildSkill => 'Build a skill',
        ReadingPurpose.finishSomething => 'Finish something',
        ReadingPurpose.exploreNewSubject => 'Explore a new subject',
        ReadingPurpose.readSomethingBeautiful => 'Read something beautiful',
        ReadingPurpose.prepareForProject => 'Prepare for a project',
      };
}

enum FictionPreference { fiction, nonfiction, either }

extension FictionPreferenceLabel on FictionPreference {
  String get label => switch (this) {
        FictionPreference.fiction => 'Fiction',
        FictionPreference.nonfiction => 'Nonfiction',
        FictionPreference.either => 'Either',
      };
}

enum ContinuityPreference { continueExisting, startNew, either }

extension ContinuityPreferenceLabel on ContinuityPreference {
  String get label => switch (this) {
        ContinuityPreference.continueExisting => 'Continue what I started',
        ContinuityPreference.startNew => 'Start something new',
        ContinuityPreference.either => 'Either',
      };
}

enum ScreenPreference { any, noScreen }

extension ScreenPreferenceLabel on ScreenPreference {
  String get label => switch (this) {
        ScreenPreference.any => 'Any',
        ScreenPreference.noScreen => 'No screen',
      };
}

@freezed
class RecommendationCriteria with _$RecommendationCriteria {
  const factory RecommendationCriteria({
    ReadingMood? mood,
    EnergyLevel? energy,
    AvailableTime? availableTime,
    ReadingPurpose? purpose,
    BookFormat? preferredFormat,
    BookDifficulty? preferredDifficulty,
    FictionPreference? fictionPreference,
    ContinuityPreference? continuityPreference,
    ScreenPreference? screenPreference,
    String? language,
    String? freeTextIntent,
    @Default(false) bool includeAbandoned,
    @Default(false) bool somethingDifferent,
  }) = _RecommendationCriteria;
}
