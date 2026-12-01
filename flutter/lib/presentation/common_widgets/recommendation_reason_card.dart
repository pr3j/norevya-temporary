import 'package:flutter/material.dart';
import 'package:norevya/domain/services/recommendation/recommendation_result.dart';
import 'package:norevya/theme/radius.dart';
import 'package:norevya/theme/spacing.dart';

class RecommendationReasonCard extends StatelessWidget {
  const RecommendationReasonCard({super.key, required this.reason, required this.confidence});
  final String reason;
  final ConfidenceLabel confidence;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(NorevyaSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: NorevyaRadius.lgRadius,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.auto_awesome_outlined, color: theme.colorScheme.onPrimaryContainer, size: 20),
          const SizedBox(width: NorevyaSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  confidence.label,
                  style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onPrimaryContainer),
                ),
                const SizedBox(height: 2),
                Text(reason, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onPrimaryContainer)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
