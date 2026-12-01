import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:norevya/presentation/common_widgets/empty_state.dart';
import 'package:norevya/presentation/common_widgets/norevya_app_bar.dart';
import 'package:norevya/presentation/common_widgets/norevya_scaffold.dart';
import 'package:norevya/providers/repository_providers.dart';
import 'package:norevya/routing/route_paths.dart';
import 'package:norevya/theme/spacing.dart';

class JournalListScreen extends ConsumerWidget {
  const JournalListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entriesAsync = ref.watch(journalEntriesStreamProvider);

    return NorevyaScaffold(
      appBar: const NorevyaAppBar(title: 'Journal'),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(RoutePaths.journalNewEntry),
        child: const Icon(Icons.add),
      ),
      body: entriesAsync.when(
        data: (entries) {
          if (entries.isEmpty) {
            return EmptyState(
              icon: Icons.edit_note_outlined,
              title: 'Your journal is empty',
              message: 'Capture what stays with you after reading — no need to do it every session.',
              actionLabel: 'Write something',
              onAction: () => context.push(RoutePaths.journalNewEntry),
            );
          }
          return ListView.separated(
            itemCount: entries.length,
            separatorBuilder: (context, index) => const SizedBox(height: NorevyaSpacing.sm),
            itemBuilder: (context, index) {
              final entry = entries[index];
              return Card(
                child: ListTile(
                  title: Text(entry.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(entry.body, maxLines: 2, overflow: TextOverflow.ellipsis),
                  trailing: Text(
                    DateFormat.MMMd().format(entry.createdAt),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  onTap: () => context.push(RoutePaths.journalEntry(entry.id)),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(child: Text('Could not load your journal: $error')),
      ),
    );
  }
}
