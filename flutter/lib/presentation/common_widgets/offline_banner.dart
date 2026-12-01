import 'package:flutter/material.dart';
import 'package:norevya/theme/spacing.dart';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: NorevyaSpacing.md, vertical: NorevyaSpacing.sm),
      color: theme.colorScheme.errorContainer,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.cloud_off_outlined, size: 16, color: theme.colorScheme.onErrorContainer),
          const SizedBox(width: NorevyaSpacing.sm),
          Expanded(
            child: Text(
              "You're offline — AI features need a connection. Everything else in Norevya still works.",
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onErrorContainer),
            ),
          ),
        ],
      ),
    );
  }
}
