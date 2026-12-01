import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:norevya/domain/entities/book.dart';
import 'package:norevya/presentation/common_widgets/book_card.dart';
import 'package:norevya/presentation/common_widgets/empty_state.dart';
import 'package:norevya/presentation/common_widgets/norevya_app_bar.dart';
import 'package:norevya/presentation/common_widgets/norevya_scaffold.dart';
import 'package:norevya/presentation/common_widgets/primary_action_button.dart';
import 'package:norevya/presentation/common_widgets/section_header.dart';
import 'package:norevya/presentation/journal/reflection_prompts.dart';
import 'package:norevya/providers/repository_providers.dart';
import 'package:norevya/routing/route_paths.dart';
import 'package:norevya/theme/spacing.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final booksAsync = ref.watch(booksStreamProvider());
    final theme = Theme.of(context);

    return NorevyaScaffold(
      appBar: const NorevyaAppBar(title: 'Norevya'),
      body: booksAsync.when(
        data: (books) {
          if (books.isEmpty) {
            return EmptyState(
              icon: Icons.auto_stories_outlined,
              title: 'Welcome to Norevya',
              message: 'Add your first books and Norevya will help you find the right one for the moment.',
              actionLabel: 'Add a book',
              onAction: () => context.push(RoutePaths.addBook),
            );
          }

          final reading = books
              .where((b) => b.status == BookStatus.reading || b.status == BookStatus.rereading)
              .toList()
            ..sort((a, b) {
              final aDate = a.lastOpenedDate ?? a.dateStarted ?? a.dateAdded;
              final bDate = b.lastOpenedDate ?? b.dateStarted ?? b.dateAdded;
              return bDate.compareTo(aDate);
            });
          final current = reading.isNotEmpty ? reading.first : null;
          final recent = books.take(5).toList();
          final dayOfYear = DateTime.now().difference(DateTime(DateTime.now().year, 1, 1)).inDays;
          final prompt = reflectionPrompts[dayOfYear % reflectionPrompts.length];

          return ListView(
            children: [
              const SizedBox(height: NorevyaSpacing.md),
              Text(_greeting(), style: theme.textTheme.headlineSmall),
              const SizedBox(height: NorevyaSpacing.lg),
              PrimaryActionButton(
                label: 'Choose my next read',
                icon: Icons.explore_outlined,
                onPressed: () => context.go(RoutePaths.choose),
              ),
              if (current != null) ...[
                const SectionHeader(title: 'Continue reading'),
                BookCard(book: current, onTap: () => context.push(RoutePaths.bookDetails(current.id))),
                const SizedBox(height: NorevyaSpacing.sm),
                PrimaryActionButton(
                  label: 'Continue reading session',
                  icon: Icons.play_circle_outline,
                  onPressed: () => context.push(RoutePaths.readingSession(current.id)),
                ),
              ],
              const SectionHeader(title: 'Recently added'),
              for (final book in recent)
                Padding(
                  padding: const EdgeInsets.only(bottom: NorevyaSpacing.sm),
                  child: BookCard(book: book, onTap: () => context.push(RoutePaths.bookDetails(book.id))),
                ),
              const SectionHeader(title: 'A small prompt'),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(NorevyaSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(prompt, style: theme.textTheme.titleMedium),
                      const SizedBox(height: NorevyaSpacing.sm),
                      PrimaryActionButton(
                        label: 'Write about this',
                        icon: Icons.edit_note_outlined,
                        onPressed: () => context.push(RoutePaths.journalNewEntry, extra: '$prompt\n'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: NorevyaSpacing.xxl),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(child: Text('Could not load your home screen: $error')),
      ),
    );
  }
}
