import 'package:freezed_annotation/freezed_annotation.dart';

part 'tag.freezed.dart';

enum TagKind { genre, mood, custom }

extension TagKindLabel on TagKind {
  String get label => switch (this) {
        TagKind.genre => 'Genre',
        TagKind.mood => 'Mood',
        TagKind.custom => 'Tag',
      };
}

@freezed
class Tag with _$Tag {
  const factory Tag({
    required String id,
    required String name,
    @Default(TagKind.custom) TagKind kind,
  }) = _Tag;
}
