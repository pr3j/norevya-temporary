import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:norevya/domain/entities/learning_goal.dart';
import 'package:norevya/presentation/common_widgets/book_card.dart';
import 'package:norevya/presentation/common_widgets/book_picker_dialog.dart';
import 'package:norevya/presentation/common_widgets/confirm_delete_dialog.dart';
import 'package:norevya/presentation/common_widgets/empty_state.dart';
import 'package:norevya/presentation/common_widgets/norevya_app_bar.dart';
import 'package:norevya/presentation/common_widgets/norevya_scaffold.dart';
import 'package:norevya/presentation/common_widgets/primary_action_button.dart';
import 'package:norevya/presentation/common_widgets/resource_card.dart';
import 'package:norevya/presentation/common_widgets/section_header.dart';
import 'package:norevya/presentation/learn/controllers/learning_goal_controller.dart';
import 'package:norevya/providers/repository_providers.dart';
import 'package:norevya/providers/service_providers.dart';
import 'package:norevya/routing/route_paths.dart';
import 'package:norevya/theme/spacing.dart';

class LearningGoalDetailsScreen extends ConsumerStatefulWidget {
  const LearningGoalDetailsScreen({super.key, required this.goalId});
  final String goalId;

  @override
  ConsumerState<LearningGoalDetailsScreen> createState() => _LearningGoalDetailsScreenState();
}

class _LearningGoalDetailsScreenState extends ConsumerState<LearningGoalDetailsScreen> {
  final _newStageController = TextEditingController();
  final _notesController = TextEditingController();
  final _nextActionController = TextEditingController();
  String? _loadedGoalId;

  @override
  void dispose() {
    _newStageController.dispose();
    _notesController.dispose();
    _nextActionController.dispose();
    super.dispose();
  }

  void _saveNotes(LearningGoal goal) {
    ref.read(learningGoalControllerProvider.notifier).save(
          goal.copyWith(notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim()),
        );
  }

  void _saveNextAction(LearningGoal goal) {
    ref.read(learningGoalControllerProvider.notifier).save(
          goal.copyWith(nextAction: _nextActionController.text.trim().isEmpty ? null : _nextActionController.text.trim()),
        );
  }

  Future<void> _addStage(String goalId) async {
    final name = _newStageController.text.trim();
    if (name.isEmpty) return;
    await ref.read(learningGoalControllerProvider.notifier).addStage(goalId, name);
    _newStageController.clear();
  }

  Future<void> _linkBook(String goalId) async {
    final book = await BookPickerDialog.show(context);
    if (book != null) {
      await ref.read(learningGoalControllerProvider.notifier).linkBook(goalId, book.id);
    }
  }

  Future<void> _reflect(LearningGoal goal) async {
    context.push(RoutePaths.journalNewEntry, extra: 'Reflecting on "${goal.title}":\n');
  }

  Future<void> _deleteGoal(LearningGoal goal) async {
    final confirmed = await ConfirmDeleteDialog.show(context, itemName: goal.title);
    if (!confirmed) return;
    final success = await ref.read(learningGoalControllerProvider.notifier).deleteGoal(goal.id);
    if (success && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final goalAsync = ref.watch(learningGoalByIdStreamProvider(widget.goalId));
    final theme = Theme.of(context);

    return NorevyaScaffold(
      appBar: const NorevyaAppBar(title: 'Learning goal', showAiAction: false, showSettingsAction: false),
      body: goalAsync.when(
        data: (goal) {
          if (goal == null) {
            return const EmptyState(
              icon: Icons.school_outlined,
              title: 'Not found',
              message: 'This learning goal may have been deleted.',
            );
          }

          if (_loadedGoalId != goal.id) {
            _notesController.text = goal.notes ?? '';
            _nextActionController.text = goal.nextAction ?? '';
            _loadedGoalId = goal.id;
          }

          final stagesAsync = ref.watch(learningStagesStreamProvider(goal.id));
          final booksAsync = ref.watch(learningGoalBooksStreamProvider(goal.id));
          final resourcesAsync = ref.watch(resourcesForGoalStreamProvider(goal.id));

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: NorevyaSpacing.lg, vertical: NorevyaSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: Text(goal.title, style: theme.textTheme.headlineSmall)),
                    IconButton(
                      tooltip: 'Delete',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _deleteGoal(goal),
                    ),
                  ],
                ),
                if (goal.description != null)
                  Padding(
                    padding: const EdgeInsets.only(top: NorevyaSpacing.xs),
                    child: Text(goal.description!, style: theme.textTheme.bodyMedium),
                  ),
                stagesAsync.when(
                  data: (stages) {
                    final total = stages.length;
                    final completed = stages.where((s) => s.completed).length;
                    return Padding(
                      padding: const EdgeInsets.only(top: NorevyaSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(value: total == 0 ? 0 : completed / total, minHeight: 6),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            total == 0 ? 'No stages yet' : '$completed of $total stages complete',
                            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    );
                  },
                  loading: () => const SizedBox.shrink(),
                  error: (e, st) => const SizedBox.shrink(),
                ),
                const SectionHeader(title: 'Next action'),
                TextField(
                  controller: _nextActionController,
                  decoration: const InputDecoration(hintText: 'What\'s the next concrete step?'),
                  onEditingComplete: () => _saveNextAction(goal),
                  onTapOutside: (_) => _saveNextAction(goal),
                ),
                const SectionHeader(title: 'Stages'),
                stagesAsync.when(
                  data: (stages) => Column(
                    children: [
                      for (final stage in stages)
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            stage.name,
                            style: stage.completed ? const TextStyle(decoration: TextDecoration.lineThrough) : null,
                          ),
                          value: stage.completed,
                          onChanged: (v) => ref
                              .read(learningGoalControllerProvider.notifier)
                              .setStageCompleted(stage.id, v ?? false),
                          secondary: IconButton(
                            tooltip: 'Remove stage',
                            icon: const Icon(Icons.close, size: 18),
                            onPressed: () => ref.read(learningGoalControllerProvider.notifier).deleteStage(stage.id),
                          ),
                        ),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _newStageController,
                              decoration: const InputDecoration(hintText: '+ Add a stage'),
                              onSubmitted: (_) => _addStage(goal.id),
                            ),
                          ),
                          IconButton(icon: const Icon(Icons.add), onPressed: () => _addStage(goal.id)),
                        ],
                      ),
                    ],
                  ),
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, st) => Text('Could not load stages: $e'),
                ),
                const SectionHeader(title: 'Books related to this goal'),
                booksAsync.when(
                  data: (books) => Column(
                    children: [
                      for (final book in books)
                        Padding(
                          padding: const EdgeInsets.only(bottom: NorevyaSpacing.sm),
                          child: BookCard(
                            book: book,
                            onTap: () => context.push(RoutePaths.bookDetails(book.id)),
                            onDelete: () => ref.read(learningGoalControllerProvider.notifier).unlinkBook(goal.id, book.id),
                          ),
                        ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: () => _linkBook(goal.id),
                          icon: const Icon(Icons.add),
                          label: const Text('Link a book you already own'),
                        ),
                      ),
                    ],
                  ),
                  loading: () => const SizedBox.shrink(),
                  error: (e, st) => const SizedBox.shrink(),
                ),
                const SectionHeader(title: 'Resources'),
                resourcesAsync.when(
                  data: (resources) => Column(
                    children: [
                      if (resources.isEmpty)
                        Text(
                          'No resources linked yet.',
                          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                      for (final resource in resources)
                        ResourceCard(
                          resource: resource,
                          onToggleCompleted: (v) =>
                              ref.read(resourceControllerProvider.notifier).setCompleted(resource.id, v),
                          onTap: () => ref.read(externalLinkServiceProvider).openUrl(resource.url),
                          onDelete: () => ref.read(resourceControllerProvider.notifier).delete(resource.id),
                        ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: () => context.push(RoutePaths.addResource(goal.id)),
                          icon: const Icon(Icons.add),
                          label: const Text('Add resource'),
                        ),
                      ),
                    ],
                  ),
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, st) => Text('Could not load resources: $e'),
                ),
                const SectionHeader(title: 'Notes'),
                TextField(
                  controller: _notesController,
                  maxLines: 4,
                  decoration: const InputDecoration(hintText: 'Anything worth remembering'),
                  onEditingComplete: () => _saveNotes(goal),
                  onTapOutside: (_) => _saveNotes(goal),
                ),
                const SizedBox(height: NorevyaSpacing.lg),
                PrimaryActionButton(
                  label: 'Reflect on this in your journal',
                  icon: Icons.edit_note_outlined,
                  onPressed: () => _reflect(goal),
                ),
                const SizedBox(height: NorevyaSpacing.xxl),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(child: Text('Could not load this goal: $error')),
      ),
    );
  }
}
