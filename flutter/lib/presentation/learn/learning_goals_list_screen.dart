import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:norevya/presentation/common_widgets/empty_state.dart';
import 'package:norevya/presentation/common_widgets/learning_goal_card.dart';
import 'package:norevya/presentation/common_widgets/norevya_app_bar.dart';
import 'package:norevya/presentation/common_widgets/norevya_scaffold.dart';
import 'package:norevya/providers/repository_providers.dart';
import 'package:norevya/routing/route_paths.dart';
import 'package:norevya/theme/spacing.dart';

class LearningGoalsListScreen extends ConsumerWidget {
  const LearningGoalsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goalsAsync = ref.watch(learningGoalsStreamProvider);

    return NorevyaScaffold(
      appBar: const NorevyaAppBar(title: 'Learn'),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(RoutePaths.addLearningGoal),
        child: const Icon(Icons.add),
      ),
      body: goalsAsync.when(
        data: (goals) {
          if (goals.isEmpty) {
            return EmptyState(
              icon: Icons.school_outlined,
              title: 'No learning goals yet',
              message: 'Learn photography, understand philosophy, prepare for a project — '
                  'Norevya helps you break it into stages and track what you\'ve read toward it.',
              actionLabel: 'Start a learning goal',
              onAction: () => context.push(RoutePaths.addLearningGoal),
            );
          }
          return ListView.separated(
            itemCount: goals.length,
            separatorBuilder: (context, index) => const SizedBox(height: NorevyaSpacing.sm),
            itemBuilder: (context, index) {
              final goal = goals[index];
              final stagesAsync = ref.watch(learningStagesStreamProvider(goal.id));
              return stagesAsync.when(
                data: (stages) => LearningGoalCard(
                  goal: goal,
                  stages: stages,
                  onTap: () => context.push(RoutePaths.learningGoalDetails(goal.id)),
                ),
                loading: () => LearningGoalCard(
                  goal: goal,
                  stages: const [],
                  onTap: () => context.push(RoutePaths.learningGoalDetails(goal.id)),
                ),
                error: (e, st) => const SizedBox.shrink(),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(child: Text('Could not load your learning goals: $error')),
      ),
    );
  }
}
