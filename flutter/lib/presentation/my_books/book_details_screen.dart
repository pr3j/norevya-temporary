import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:norevya/domain/entities/book.dart';
import 'package:norevya/domain/entities/tag.dart';
import 'package:norevya/presentation/common_widgets/collection_picker_dialog.dart';
import 'package:norevya/presentation/common_widgets/confirm_delete_dialog.dart';
import 'package:norevya/presentation/common_widgets/empty_state.dart';
import 'package:norevya/presentation/common_widgets/norevya_app_bar.dart';
import 'package:norevya/presentation/common_widgets/norevya_scaffold.dart';
import 'package:norevya/presentation/common_widgets/primary_action_button.dart';
import 'package:norevya/presentation/common_widgets/reading_session_card.dart';
import 'package:norevya/presentation/common_widgets/section_header.dart';
import 'package:norevya/presentation/common_widgets/tag_selector.dart';
import 'package:norevya/presentation/my_books/controllers/book_details_controller.dart';
import 'package:norevya/providers/repository_providers.dart';
import 'package:norevya/providers/service_providers.dart';
import 'package:norevya/routing/route_paths.dart';
import 'package:norevya/theme/radius.dart';
import 'package:norevya/theme/spacing.dart';

class BookDetailsScreen extends ConsumerStatefulWidget {
  const BookDetailsScreen({super.key, required this.bookId});
  final String bookId;

  @override
  ConsumerState<BookDetailsScreen> createState() => _BookDetailsScreenState();
}

class _BookDetailsScreenState extends ConsumerState<BookDetailsScreen> {
  final _notesController = TextEditingController();
  String? _loadedBookIdForNotes;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _saveNotes(Book book) {
    final trimmed = _notesController.text.trim();
    ref.read(bookDetailsControllerProvider.notifier).updateBook(book.copyWith(notes: trimmed.isEmpty ? null : trimmed));
  }

  @override
  Widget build(BuildContext context) {
    final bookAsync = ref.watch(bookByIdStreamProvider(widget.bookId));
    final theme = Theme.of(context);

    return NorevyaScaffold(
      appBar: const NorevyaAppBar(title: 'Book details', showAiAction: false, showSettingsAction: false),
      body: bookAsync.when(
        data: (book) {
          if (book == null) {
            return const EmptyState(
              icon: Icons.menu_book_outlined,
              title: 'Not found',
              message: 'This book may have been deleted.',
            );
          }

          if (_loadedBookIdForNotes != book.id) {
            _notesController.text = book.notes ?? '';
            _loadedBookIdForNotes = book.id;
          }

          final allTagsAsync = ref.watch(tagsStreamProvider);
          final bookTagsAsync = ref.watch(bookTagsStreamProvider(book.id));
          final allCollectionsAsync = ref.watch(collectionsStreamProvider);
          final bookCollectionsAsync = ref.watch(bookCollectionsStreamProvider(book.id));

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: NorevyaSpacing.lg, vertical: NorevyaSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: NorevyaRadius.mdRadius,
                      child: book.coverPath != null
                          ? Image.file(File(book.coverPath!), width: 96, height: 128, fit: BoxFit.cover)
                          : Container(
                              width: 96,
                              height: 128,
                              color: theme.colorScheme.surfaceContainerHigh,
                              child: Icon(Icons.menu_book_outlined, size: 32, color: theme.colorScheme.onSurfaceVariant),
                            ),
                    ),
                    const SizedBox(width: NorevyaSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(book.title, style: theme.textTheme.headlineSmall),
                          if (book.subtitle != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(book.subtitle!, style: theme.textTheme.bodyMedium),
                            ),
                          if (book.authors.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: NorevyaSpacing.xs),
                              child: Text(
                                book.authors.join(', '),
                                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                              ),
                            ),
                          const SizedBox(height: NorevyaSpacing.sm),
                          Wrap(
                            children: [
                              IconButton(
                                tooltip: book.favorite ? 'Unfavorite' : 'Favorite',
                                icon: Icon(book.favorite ? Icons.favorite : Icons.favorite_border),
                                onPressed: () => ref
                                    .read(bookDetailsControllerProvider.notifier)
                                    .updateBook(book.copyWith(favorite: !book.favorite)),
                              ),
                              IconButton(
                                tooltip: 'Edit details',
                                icon: const Icon(Icons.edit_outlined),
                                onPressed: () => context.push(RoutePaths.editBook(book.id)),
                              ),
                              IconButton(
                                tooltip: 'Delete',
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () async {
                                  final confirmed = await ConfirmDeleteDialog.show(context, itemName: book.title);
                                  if (!confirmed) return;
                                  final ok =
                                      await ref.read(bookDetailsControllerProvider.notifier).deleteBook(book.id);
                                  if (ok && context.mounted) context.pop();
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: NorevyaSpacing.md),
                  child: PrimaryActionButton(
                    label: 'Start a reading session',
                    icon: Icons.play_circle_outline,
                    onPressed: () => context.push(RoutePaths.readingSession(book.id)),
                  ),
                ),
                const SectionHeader(title: 'Status & progress'),
                DropdownButtonFormField<BookStatus>(
                  initialValue: book.status,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: BookStatus.values.map((s) => DropdownMenuItem(value: s, child: Text(s.label))).toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    ref.read(bookDetailsControllerProvider.notifier).updateBook(book.copyWith(status: value));
                  },
                ),
                const SizedBox(height: NorevyaSpacing.md),
                Text('Progress: ${((book.progressPercent ?? 0) * 100).round()}%'),
                Slider(
                  value: book.progressPercent ?? 0,
                  onChanged: (value) =>
                      ref.read(bookDetailsControllerProvider.notifier).updateBook(book.copyWith(progressPercent: value)),
                ),
                const SectionHeader(title: 'Your rating'),
                Text((book.rating ?? 0) == 0 ? 'Not rated' : (book.rating ?? 0).toStringAsFixed(1)),
                Slider(
                  value: book.rating ?? 0,
                  min: 0,
                  max: 5,
                  divisions: 10,
                  label: (book.rating ?? 0).toStringAsFixed(1),
                  onChanged: (value) =>
                      ref.read(bookDetailsControllerProvider.notifier).updateBook(book.copyWith(rating: value)),
                ),
                const SectionHeader(title: 'Tags'),
                allTagsAsync.when(
                  data: (allTags) => bookTagsAsync.when(
                    data: (bookTags) => TagSelector(
                      allTags: allTags,
                      selectedTagIds: bookTags.map((t) => t.id).toSet(),
                      onToggle: (tag) {
                        final ids = bookTags.map((t) => t.id).toSet();
                        if (!ids.remove(tag.id)) ids.add(tag.id);
                        ref.read(bookDetailsControllerProvider.notifier).setTags(book.id, ids.toList());
                      },
                      onCreateNew: (name) async {
                        final result = await ref.read(tagRepositoryProvider).findOrCreate(name, TagKind.custom);
                        result.when(
                          success: (tag) {
                            final ids = bookTags.map((t) => t.id).toSet()..add(tag.id);
                            ref.read(bookDetailsControllerProvider.notifier).setTags(book.id, ids.toList());
                          },
                          failure: (_) {},
                        );
                      },
                    ),
                    loading: () => const SizedBox.shrink(),
                    error: (e, st) => const SizedBox.shrink(),
                  ),
                  loading: () => const SizedBox.shrink(),
                  error: (e, st) => const SizedBox.shrink(),
                ),
                const SectionHeader(title: 'Collections'),
                allCollectionsAsync.when(
                  data: (allCollections) => bookCollectionsAsync.when(
                    data: (bookCollections) => Wrap(
                      spacing: NorevyaSpacing.sm,
                      runSpacing: NorevyaSpacing.sm,
                      children: [
                        for (final c in bookCollections) Chip(label: Text(c.name)),
                        ActionChip(
                          avatar: const Icon(Icons.add, size: 16),
                          label: const Text('Manage'),
                          onPressed: () async {
                            final selected = await CollectionPickerDialog.show(
                              context,
                              allCollections: allCollections,
                              initiallySelectedIds: bookCollections.map((c) => c.id).toSet(),
                            );
                            if (selected != null) {
                              ref.read(bookDetailsControllerProvider.notifier).setCollections(book.id, selected.toList());
                            }
                          },
                        ),
                      ],
                    ),
                    loading: () => const SizedBox.shrink(),
                    error: (e, st) => const SizedBox.shrink(),
                  ),
                  loading: () => const SizedBox.shrink(),
                  error: (e, st) => const SizedBox.shrink(),
                ),
                const SectionHeader(title: 'Your notes'),
                TextField(
                  controller: _notesController,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    hintText: 'Why this book, what you think, anything to remember...',
                  ),
                  onEditingComplete: () => _saveNotes(book),
                  onTapOutside: (_) => _saveNotes(book),
                ),
                if (book.description != null) ...[
                  const SectionHeader(title: 'Description'),
                  Text(book.description!, style: theme.textTheme.bodyMedium),
                ],
                if (book.availabilityLink != null || book.purchaseLink != null) ...[
                  const SectionHeader(title: 'Links'),
                  if (book.availabilityLink != null)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.link),
                      title: const Text('Where to read or borrow'),
                      onTap: () => ref.read(externalLinkServiceProvider).openUrl(book.availabilityLink!),
                    ),
                  if (book.purchaseLink != null)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.shopping_bag_outlined),
                      title: const Text('Where to buy'),
                      onTap: () => ref.read(externalLinkServiceProvider).openUrl(book.purchaseLink!),
                    ),
                ],
                const SectionHeader(title: 'Recommendations'),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text("Don't recommend this book"),
                  subtitle: const Text('Excluded from Choose for Me'),
                  value: book.doNotRecommend,
                  onChanged: (value) =>
                      ref.read(bookDetailsControllerProvider.notifier).updateBook(book.copyWith(doNotRecommend: value)),
                ),
                const SectionHeader(title: 'Reading history'),
                ref.watch(readingSessionsForBookStreamProvider(book.id)).when(
                      data: (sessions) => sessions.isEmpty
                          ? Text(
                              'No sessions yet.',
                              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                            )
                          : Column(children: [for (final s in sessions.take(5)) ReadingSessionCard(session: s)]),
                      loading: () => const SizedBox.shrink(),
                      error: (e, st) => const SizedBox.shrink(),
                    ),
                const SizedBox(height: NorevyaSpacing.xxl),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(child: Text('Could not load this book: $error')),
      ),
    );
  }
}
