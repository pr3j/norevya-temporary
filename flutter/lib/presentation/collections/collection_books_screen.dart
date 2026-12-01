import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:norevya/presentation/common_widgets/book_card.dart';
import 'package:norevya/presentation/common_widgets/empty_state.dart';
import 'package:norevya/presentation/common_widgets/norevya_app_bar.dart';
import 'package:norevya/presentation/common_widgets/norevya_scaffold.dart';
import 'package:norevya/providers/repository_providers.dart';
import 'package:norevya/routing/route_paths.dart';
import 'package:norevya/theme/spacing.dart';

class CollectionBooksScreen extends ConsumerWidget {
  const CollectionBooksScreen({super.key, required this.collectionId, required this.collectionName});
  final String collectionId;
  final String collectionName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final booksAsync = ref.watch(booksInCollectionStreamProvider(collectionId));

    return NorevyaScaffold(
      appBar: NorevyaAppBar(title: collectionName, showAiAction: false, showSettingsAction: false),
      body: booksAsync.when(
        data: (books) {
          if (books.isEmpty) {
            return const EmptyState(
              icon: Icons.collections_bookmark_outlined,
              title: 'Nothing here yet',
              message: "Add books to this collection from a book's details screen.",
            );
          }
          return ListView.separated(
            itemCount: books.length,
            separatorBuilder: (context, index) => const SizedBox(height: NorevyaSpacing.sm),
            itemBuilder: (context, index) {
              final book = books[index];
              return BookCard(book: book, onTap: () => context.push(RoutePaths.bookDetails(book.id)));
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(child: Text('Could not load this collection: $error')),
      ),
    );
  }
}
