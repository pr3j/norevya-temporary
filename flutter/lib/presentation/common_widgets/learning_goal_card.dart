import 'package:flutter/material.dart';
import 'package:norevya/domain/entities/learning_goal.dart';
import 'package:norevya/domain/entities/learning_stage.dart';
import 'package:norevya/theme/spacing.dart';

class LearningGoalCard extends StatelessWidget {
  const LearningGoalCard({super.key, required this.goal, required this.stages, this.onTap});
  final LearningGoal goal;
  final List<LearningStage> stages;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = stages.length;
    final completed = stages.where((s) => s.completed).length;
    final progress = total == 0 ? 0.0 : completed / total;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(NorevyaSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(goal.title, style: theme.textTheme.titleMedium),
              if (goal.description != null)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    goal.description!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ),
              const SizedBox(height: NorevyaSpacing.sm),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(value: progress, minHeight: 6),
              ),
              const SizedBox(height: 4),
              Text(
                total == 0 ? 'No stages yet' : '$completed of $total stages',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
