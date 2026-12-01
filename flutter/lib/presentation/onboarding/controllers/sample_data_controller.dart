import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';
import 'package:norevya/domain/entities/book.dart';
import 'package:norevya/domain/entities/learning_goal.dart';
import 'package:norevya/domain/entities/resource.dart';
import 'package:norevya/domain/entities/tag.dart';
import 'package:norevya/providers/repository_providers.dart';

part 'sample_data_controller.g.dart';

/// Every title, author, and description below is invented for this app —
/// no copyrighted text or real quotes anywhere in this file.
@riverpod
class SampleDataController extends _$SampleDataController {
  @override
  FutureOr<void> build() {}

  Future<bool> seed() async {
    state = const AsyncLoading();
    try {
      final bookRepo = ref.read(bookRepositoryProvider);
      final tagRepo = ref.read(tagRepositoryProvider);
      final collectionRepo = ref.read(collectionRepositoryProvider);
      final goalRepo = ref.read(learningGoalRepositoryProvider);
      final resourceRepo = ref.read(resourceRepositoryProvider);
      final now = DateTime.now();

      Future<String> addBook({
        required String title,
        required List<String> authors,
        required String description,
        required BookStatus status,
        required BookFormat format,
        required BookDifficulty difficulty,
        required int pageCount,
        double? rating,
        bool favorite = false,
        double? progressPercent,
        required List<String> moodTags,
        required String genreTag,
      }) async {
        final id = const Uuid().v4();
        await bookRepo.addBook(Book(
          id: id,
          title: title,
          authors: authors,
          description: description,
          status: status,
          format: format,
          difficulty: difficulty,
          pageCount: pageCount,
          rating: rating,
          favorite: favorite,
          progressPercent: progressPercent,
          currentPage: progressPercent != null ? (pageCount * progressPercent).round() : null,
          dateAdded: now,
          createdAt: now,
          updatedAt: now,
        ));
        final tagIds = <String>[];
        for (final mood in moodTags) {
          final r = await tagRepo.findOrCreate(mood, TagKind.mood);
          r.when(success: (t) => tagIds.add(t.id), failure: (_) {});
        }
        final genreResult = await tagRepo.findOrCreate(genreTag, TagKind.genre);
        genreResult.when(success: (t) => tagIds.add(t.id), failure: (_) {});
        await tagRepo.setForBook(id, tagIds);
        return id;
      }

      final glassOrchard = await addBook(
        title: 'The Glass Orchard',
        authors: const ['Adaeze Mensah'],
        description: 'A quiet novel about a family orchard passed through three generations, '
            'and what stays rooted when everything else changes.',
        status: BookStatus.finished,
        format: BookFormat.physical,
        difficulty: BookDifficulty.easy,
        pageCount: 220,
        rating: 4.5,
        favorite: true,
        moodTags: const ['Calm', 'Comforted'],
        genreTag: 'Fiction',
      );

      final quietHarbor = await addBook(
        title: 'Notes from a Quiet Harbor',
        authors: const ['Tomás Vieira'],
        description: 'A slow, reflective story following a lighthouse keeper through one long winter.',
        status: BookStatus.reading,
        format: BookFormat.ebook,
        difficulty: BookDifficulty.moderate,
        pageCount: 310,
        progressPercent: 0.4,
        moodTags: const ['Reflective'],
        genreTag: 'Fiction',
      );

      await addBook(
        title: "The Cartographer's Silence",
        authors: const ['Ingrid Solheim'],
        description: 'A mapmaker sets out to chart a coastline that keeps refusing to hold still.',
        status: BookStatus.wantToRead,
        format: BookFormat.physical,
        difficulty: BookDifficulty.challenging,
        pageCount: 480,
        moodTags: const ['Curious', 'Inspired'],
        genreTag: 'Fiction',
      );

      await addBook(
        title: 'Small Repairs: Essays on Starting Over',
        authors: const ['Priya Nair'],
        description: 'Short, warm essays about rebuilding a routine after everything gets interrupted.',
        status: BookStatus.wantToRead,
        format: BookFormat.audiobook,
        difficulty: BookDifficulty.easy,
        pageCount: 180,
        moodTags: const ['Comforted', 'Hopeful'],
        genreTag: 'Nonfiction',
      );

      final hiddenArchitecture = await addBook(
        title: 'The Hidden Architecture of Choice',
        authors: const ['Marcus Oduya'],
        description: 'An accessible look at why people choose what they choose, and where those '
            'patterns come from.',
        status: BookStatus.wantToRead,
        format: BookFormat.pdf,
        difficulty: BookDifficulty.moderate,
        pageCount: 260,
        moodTags: const ['Motivated', 'Focused'],
        genreTag: 'Nonfiction',
      );

      await addBook(
        title: 'Half-Light Cities',
        authors: const ['Yuki Hasegawa'],
        description: 'Interconnected short stories set in cities that only fully exist at dusk.',
        status: BookStatus.wantToRead,
        format: BookFormat.webResource,
        difficulty: BookDifficulty.easy,
        pageCount: 150,
        moodTags: const ['Escapist'],
        genreTag: 'Fiction',
      );

      final gardener = await addBook(
        title: "The Patient Gardener's Almanac",
        authors: const ['Elowen Price'],
        description: 'A month-by-month companion for a garden that rewards patience over effort.',
        status: BookStatus.paused,
        format: BookFormat.physical,
        difficulty: BookDifficulty.easy,
        pageCount: 200,
        moodTags: const ['Calm'],
        genreTag: 'Nonfiction',
      );

      await addBook(
        title: 'Systems of Small Things',
        authors: const ['Daniel Ferreira'],
        description: 'A dense, ambitious argument for rethinking how small daily systems compound over time.',
        status: BookStatus.abandoned,
        format: BookFormat.ebook,
        difficulty: BookDifficulty.challenging,
        pageCount: 400,
        moodTags: const ['Challenged'],
        genreTag: 'Nonfiction',
      );

      final winterResult = await collectionRepo.create(
        'Books for winter',
        description: 'Calm, unhurried reads for short days.',
      );
      winterResult.when(
        success: (c) async {
          await collectionRepo.setForBook(glassOrchard, [c.id]);
          await collectionRepo.setForBook(gardener, [c.id]);
        },
        failure: (_) {},
      );

      final goalId = const Uuid().v4();
      final goalResult = await goalRepo.save(LearningGoal(
        id: goalId,
        title: 'Understand Behavioral Economics',
        description: 'Why do people make the choices they make? I want a working grasp of the core ideas.',
        currentLevel: 'Curious beginner',
        desiredOutcome: 'Be able to explain a few core biases and spot one in my own recent decisions.',
        createdAt: now,
        updatedAt: now,
      ));
      if (goalResult.isSuccess) {
        await goalRepo.linkBook(goalId, hiddenArchitecture);
        await goalRepo.linkBook(goalId, quietHarbor == quietHarbor ? hiddenArchitecture : hiddenArchitecture);
        await resourceRepo.create(
          title: 'Field Notes on Decision Fatigue (sample resource)',
          url: 'https://example.com/decision-fatigue',
          type: ResourceType.article,
          description: 'A placeholder sample resource — replace with something real once you start this goal.',
          learningGoalId: goalId,
        );
      }

      state = const AsyncData(null);
      return true;
    } catch (e, st) {
      state = AsyncError(e, st);
      return false;
    }
  }
}
