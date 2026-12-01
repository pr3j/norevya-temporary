import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:norevya/domain/entities/book.dart';
import 'package:norevya/domain/entities/recommendation_feedback.dart';
import 'package:norevya/presentation/choose_for_me/controllers/recommendation_controller.dart';
import 'package:norevya/presentation/common_widgets/empty_state.dart';
import 'package:norevya/presentation/common_widgets/norevya_app_bar.dart';
import 'package:norevya/presentation/common_widgets/norevya_scaffold.dart';
import 'package:norevya/presentation/common_widgets/primary_action_button.dart';
import 'package:norevya/presentation/common_widgets/recommendation_reason_card.dart';
import 'package:norevya/routing/route_paths.dart';
import 'package:norevya/theme/radius.dart';
import 'package:norevya/theme/spacing.dart';

class RecommendationResultScreen extends ConsumerWidget {
  const RecommendationResultScreen({super.key});

  Future<void> _showWhyThis(BuildContext context, WidgetRef ref, List<String> factors, String reason) async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Why this?'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(reason),
              if (factors.isNotEmpty) ...[
                const SizedBox(height: NorevyaSpacing.md),
                for (final f in factors) Padding(padding: const EdgeInsets.only(bottom: 4), child: Text('• $f')),
              ],
            ],
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Close'))],
      ),
    );
  }

  Future<void> _giveFeedback(BuildContext context, WidgetRef ref, RecommendationFeedbackType type) async {
    await ref.read(recommendationControllerProvider.notifier).recordFeedback(type);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Thanks — noted "${type.label}".')));
    if (type == RecommendationFeedbackType.notNow || type == RecommendationFeedbackType.wantSomethingDifferent) {
      await ref.read(recommendationControllerProvider.notifier).pickAnother();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(recommendationControllerProvider);
    final theme = Theme.of(context);

    return NorevyaScaffold(
      appBar: const NorevyaAppBar(title: 'Your next read', showAiAction: false, showSettingsAction: false),
      body: state.when(
        data: (outcome) {
          if (outcome == null) {
            return const EmptyState(
              icon: Icons.explore_off_outlined,
              title: 'Nothing fits right now',
              message: 'Try loosening a filter — a specific format or language can rule out your whole shelf.',
            );
          }
          final result = outcome.result;
          final book = result.book;

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: NorevyaSpacing.lg, vertical: NorevyaSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: ClipRRect(
                    borderRadius: NorevyaRadius.lgRadius,
                    child: book.coverPath != null
                        ? Image.file(File(book.coverPath!), width: 140, height: 190, fit: BoxFit.cover)
                        : Container(
                            width: 140,
                            height: 190,
                            color: theme.colorScheme.surfaceContainerHigh,
                            child: Icon(Icons.menu_book_outlined, size: 40, color: theme.colorScheme.onSurfaceVariant),
                          ),
                  ),
                ),
                const SizedBox(height: NorevyaSpacing.lg),
                Text(book.title, style: theme.textTheme.headlineSmall, textAlign: TextAlign.center),
                if (book.authors.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: NorevyaSpacing.xs),
                    child: Text(
                      book.authors.join(', '),
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ),
                const SizedBox(height: NorevyaSpacing.md),
                RecommendationReasonCard(reason: result.reason, confidence: result.confidenceLabel),
                const SizedBox(height: NorevyaSpacing.sm),
                Text(
                  'About ${result.suggestedSessionMinutes} minutes',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                if (book.status == BookStatus.reading && book.progressPercent != null) ...[
                  const SizedBox(height: NorevyaSpacing.sm),
                  LinearProgressIndicator(value: book.progressPercent),
                  const SizedBox(height: 2),
                  Text(
                    '${((book.progressPercent ?? 0) * 100).round()}% done',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
                const SizedBox(height: NorevyaSpacing.lg),
                PrimaryActionButton(
                  label: 'Start reading session',
                  icon: Icons.play_circle_outline,
                  onPressed: () => context.push(RoutePaths.readingSession(book.id)),
                ),
                const SizedBox(height: NorevyaSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => context.push(RoutePaths.bookDetails(book.id)),
                        child: const Text('Read now'),
                      ),
                    ),
                    const SizedBox(width: NorevyaSpacing.sm),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => ref.read(recommendationControllerProvider.notifier).pickAnother(),
                        child: const Text('Pick another'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: NorevyaSpacing.sm),
                Center(
                  child: TextButton(
                    onPressed: () => _showWhyThis(context, ref, result.matchedFactors, result.reason),
                    child: const Text('Why this?'),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: NorevyaSpacing.lg),
                  child: Divider(height: 1),
                ),
                Text('How was this?', style: theme.textTheme.titleMedium),
                const SizedBox(height: NorevyaSpacing.sm),
                Wrap(
                  spacing: NorevyaSpacing.sm,
                  runSpacing: NorevyaSpacing.sm,
                  children: [
                    for (final type in RecommendationFeedbackType.values)
                      ActionChip(label: Text(type.label), onPressed: () => _giveFeedback(context, ref, type)),
                  ],
                ),
                const SizedBox(height: NorevyaSpacing.xxl),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(child: Text('Could not find a recommendation: $error')),
      ),
    );
  }
}
