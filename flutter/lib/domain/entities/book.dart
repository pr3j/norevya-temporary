import 'package:freezed_annotation/freezed_annotation.dart';

part 'book.freezed.dart';

enum BookStatus { wantToRead, reading, finished, paused, abandoned, rereading }

enum BookFormat { physical, ebook, audiobook, pdf, webResource, borrowed, subscription, other }

enum BookDifficulty { easy, moderate, challenging }

extension BookStatusLabel on BookStatus {
  String get label => switch (this) {
        BookStatus.wantToRead => 'Want to read',
        BookStatus.reading => 'Reading',
        BookStatus.finished => 'Finished',
        BookStatus.paused => 'Paused',
        BookStatus.abandoned => 'Abandoned',
        BookStatus.rereading => 'Rereading',
      };
}

extension BookFormatLabel on BookFormat {
  String get label => switch (this) {
        BookFormat.physical => 'Physical',
        BookFormat.ebook => 'Ebook',
        BookFormat.audiobook => 'Audiobook',
        BookFormat.pdf => 'PDF',
        BookFormat.webResource => 'Web resource',
        BookFormat.borrowed => 'Borrowed',
        BookFormat.subscription => 'Subscription',
        BookFormat.other => 'Other',
      };
}

extension BookDifficultyLabel on BookDifficulty {
  String get label => switch (this) {
        BookDifficulty.easy => 'Easy',
        BookDifficulty.moderate => 'Moderate',
        BookDifficulty.challenging => 'Challenging',
      };
}

@freezed
class Book with _$Book {
  const factory Book({
    required String id,
    required String title,
    String? subtitle,
    @Default(<String>[]) List<String> authors,
    String? isbn,
    String? edition,
    String? publisher,
    int? publicationYear,
    int? pageCount,
    String? language,
    String? coverPath,
    String? description,
    String? userSummary,
    double? rating,
    String? notes,
    BookDifficulty? difficulty,
    int? estimatedReadingMinutes,
    String? location,
    String? availabilityLink,
    String? purchaseLink,
    @Default(BookStatus.wantToRead) BookStatus status,
    @Default(BookFormat.physical) BookFormat format,
    int? currentPage,
    double? progressPercent,
    required DateTime dateAdded,
    DateTime? dateStarted,
    DateTime? dateFinished,
    DateTime? datePaused,
    DateTime? lastOpenedDate,
    @Default(false) bool favorite,
    @Default(true) bool recommendationEligible,
    @Default(false) bool doNotRecommend,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _Book;
}
