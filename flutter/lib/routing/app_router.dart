import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:norevya/presentation/ai/ai_chat_screen.dart';
import 'package:norevya/presentation/ai/ai_settings_screen.dart';
import 'package:norevya/presentation/choose_for_me/choose_criteria_screen.dart';
import 'package:norevya/presentation/choose_for_me/recommendation_result_screen.dart';
import 'package:norevya/presentation/collections/collection_books_screen.dart';
import 'package:norevya/presentation/collections/collections_screen.dart';
import 'package:norevya/presentation/home/home_screen.dart';
import 'package:norevya/presentation/journal/journal_entry_editor_screen.dart';
import 'package:norevya/presentation/journal/journal_list_screen.dart';
import 'package:norevya/presentation/learn/add_learning_goal_screen.dart';
import 'package:norevya/presentation/learn/add_resource_screen.dart';
import 'package:norevya/presentation/learn/learning_goal_details_screen.dart';
import 'package:norevya/presentation/learn/learning_goals_list_screen.dart';
import 'package:norevya/presentation/my_books/add_book_screen.dart';
import 'package:norevya/presentation/my_books/book_details_screen.dart';
import 'package:norevya/presentation/my_books/book_list_screen.dart';
import 'package:norevya/presentation/my_books/edit_book_screen.dart';
import 'package:norevya/presentation/reading_session/reading_session_screen.dart';
import 'package:norevya/presentation/settings/settings_screen.dart';
import 'package:norevya/routing/app_shell.dart';
import 'package:norevya/routing/route_paths.dart';

part 'app_router.g.dart';

@Riverpod(keepAlive: true)
GoRouter goRouter(Ref ref) {
  return GoRouter(
    initialLocation: RoutePaths.home,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: RoutePaths.home, builder: (context, state) => const HomeScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: RoutePaths.books, builder: (context, state) => const BookListScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: RoutePaths.choose,
              builder: (context, state) => const ChooseCriteriaScreen(),
              routes: [
                GoRoute(path: 'result', builder: (context, state) => const RecommendationResultScreen()),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: RoutePaths.learn, builder: (context, state) => const LearningGoalsListScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: RoutePaths.journal, builder: (context, state) => const JournalListScreen()),
          ]),
        ],
      ),
      // Full-screen pushes, deliberately outside the shell. Static
      // segments ('add', 'new') are listed before their sibling ':id'
      // wildcards so they're never swallowed as an id.
      GoRoute(path: RoutePaths.addBook, builder: (context, state) => const AddBookScreen()),
      GoRoute(
        path: '/books/:id/edit',
        builder: (context, state) => EditBookScreen(bookId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/books/:id',
        builder: (context, state) => BookDetailsScreen(bookId: state.pathParameters['id']!),
      ),
      GoRoute(path: RoutePaths.collections, builder: (context, state) => const CollectionsScreen()),
      GoRoute(
        path: '/collections/:id',
        builder: (context, state) => CollectionBooksScreen(
          collectionId: state.pathParameters['id']!,
          collectionName: state.extra as String? ?? 'Collection',
        ),
      ),
      GoRoute(
        path: '/session/:bookId',
        builder: (context, state) => ReadingSessionScreen(bookId: state.pathParameters['bookId']!),
      ),
      GoRoute(
        path: RoutePaths.journalNewEntry,
        builder: (context, state) => JournalEntryEditorScreen(initialBody: state.extra as String?),
      ),
      GoRoute(
        path: '/journal/entry/:id',
        builder: (context, state) => JournalEntryEditorScreen(entryId: state.pathParameters['id']),
      ),
      GoRoute(path: RoutePaths.addLearningGoal, builder: (context, state) => const AddLearningGoalScreen()),
      GoRoute(
        path: '/learn/:id/resource/add',
        builder: (context, state) => AddResourceScreen(learningGoalId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/learn/:id',
        builder: (context, state) => LearningGoalDetailsScreen(goalId: state.pathParameters['id']!),
      ),
      GoRoute(path: RoutePaths.aiChat, builder: (context, state) => const AiChatScreen()),
      GoRoute(path: RoutePaths.aiSettings, builder: (context, state) => const AiSettingsScreen()),
      GoRoute(path: RoutePaths.settings, builder: (context, state) => const SettingsScreen()),
    ],
  );
}
