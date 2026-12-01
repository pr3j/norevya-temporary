import 'package:freezed_annotation/freezed_annotation.dart';

part 'resource.freezed.dart';

enum ResourceType { article, website, youtubeVideo, podcast, onlineBook, course, pdf, other }

extension ResourceTypeLabel on ResourceType {
  String get label => switch (this) {
        ResourceType.article => 'Article',
        ResourceType.website => 'Website',
        ResourceType.youtubeVideo => 'YouTube video',
        ResourceType.podcast => 'Podcast',
        ResourceType.onlineBook => 'Online book',
        ResourceType.course => 'Course',
        ResourceType.pdf => 'PDF',
        ResourceType.other => 'Other',
      };
}

/// Per the spec: every externally-surfaced resource must be marked with
/// where it came from. Manual creation (the only path that exists before
/// Phase 7's AI) always sets userAdded — nothing here is fabricated as
/// aiSuggested ahead of there being an AI to suggest it.
enum ResourceSourceLabel { userAdded, alreadyInMyBooks, externalLink, aiSuggested, needsVerification }

extension ResourceSourceLabelText on ResourceSourceLabel {
  String get label => switch (this) {
        ResourceSourceLabel.userAdded => 'User-added',
        ResourceSourceLabel.alreadyInMyBooks => 'Already in My Books',
        ResourceSourceLabel.externalLink => 'External link',
        ResourceSourceLabel.aiSuggested => 'AI-suggested',
        ResourceSourceLabel.needsVerification => 'Needs verification',
      };
}

@freezed
class Resource with _$Resource {
  const factory Resource({
    required String id,
    required String title,
    required String url,
    @Default(ResourceType.article) ResourceType type,
    String? description,
    String? creator,
    @Default(ResourceSourceLabel.userAdded) ResourceSourceLabel sourceLabel,
    @Default(false) bool completed,
    String? notes,
    required DateTime dateSaved,
  }) = _Resource;
}
