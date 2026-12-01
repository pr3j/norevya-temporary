import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:norevya/presentation/common_widgets/book_card.dart';
import 'package:norevya/presentation/common_widgets/confirm_delete_dialog.dart';
import 'package:norevya/presentation/common_widgets/empty_state.dart';
import 'package:norevya/presentation/common_widgets/norevya_app_bar.dart';
import 'package:norevya/presentation/common_widgets/norevya_scaffold.dart';
import 'package:norevya/providers/repository_providers.dart';
import 'package:norevya/routing/route_paths.dart';
import 'package:norevya/theme/spacing.dart';

class BookListScreen extends ConsumerStatefulWidget {
  const BookListScreen({super.key});

  @override
  ConsumerState<BookListScreen> createState() => _BookListScreenState();
}

class _BookListScreenState extends ConsumerState<BookListScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final booksAsync = ref.watch(booksStreamProvider(searchQuery: _query.isEmpty ? null : _query));

    return NorevyaScaffold(
      appBar: NorevyaAppBar(
        title: 'My Books',
        extraActions: [
          IconButton(
            tooltip: 'Collections',
            icon: const Icon(Icons.collections_bookmark_outlined),
            onPressed: () => context.push(RoutePaths.collections),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(RoutePaths.addBook),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          const SizedBox(height: NorevyaSpacing.md),
          TextField(
            controller: _searchController,
            decoration: const InputDecoration(hintText: 'Search your books', prefixIcon: Icon(Icons.search)),
            onChanged: (value) => setState(() => _query = value),
          ),
          const SizedBox(height: NorevyaSpacing.md),
          Expanded(
            child: booksAsync.when(
              data: (books) {
                if (books.isEmpty) {
                  return EmptyState(
                    icon: Icons.menu_book_outlined,
                    title: _query.isEmpty ? 'Your collection is empty' : 'No matches',
                    message: _query.isEmpty
                        ? 'Add your first book and Norevya will help you find the right one for the moment.'
                        : 'Try a different search.',
                    actionLabel: _query.isEmpty ? 'Add a book' : null,
                    onAction: _query.isEmpty ? () => context.push(RoutePaths.addBook) : null,
                  );
                }
                return ListView.separated(
                  itemCount: books.length,
                  separatorBuilder: (context, index) => const SizedBox(height: NorevyaSpacing.sm),
                  itemBuilder: (context, index) {
                    final book = books[index];
                    return BookCard(
                      book: book,
                      onTap: () => context.push(RoutePaths.bookDetails(book.id)),
                      onDelete: () async {
                        final confirmed = await ConfirmDeleteDialog.show(context, itemName: book.title);
                        if (confirmed) {
                          await ref.read(bookRepositoryProvider).deleteBook(book.id);
                        }
                      },
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => Center(child: Text('Could not load your books: $error')),
            ),
          ),
        ],
      ),
    );
  }
}
