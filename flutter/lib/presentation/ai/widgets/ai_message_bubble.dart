import 'package:flutter/material.dart';
import 'package:norevya/domain/entities/ai_message.dart';
import 'package:norevya/theme/radius.dart';
import 'package:norevya/theme/spacing.dart';

class AiMessageBubble extends StatelessWidget {
  const AiMessageBubble({super.key, required this.message});
  final AiMessage message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isUser = message.role == AiMessageRole.user;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
            padding: const EdgeInsets.symmetric(horizontal: NorevyaSpacing.md, vertical: NorevyaSpacing.sm),
            decoration: BoxDecoration(
              color: isUser ? theme.colorScheme.primaryContainer : theme.colorScheme.surfaceContainer,
              borderRadius: NorevyaRadius.lgRadius,
            ),
            child: Text(
              message.content,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: isUser ? theme.colorScheme.onPrimaryContainer : theme.colorScheme.onSurface,
              ),
            ),
          ),
          if (message.contextSummary != null && message.contextSummary!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2, left: 4, right: 4),
              child: Text(
                'Shared: ${message.contextSummary}',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
        ],
      ),
    );
  }
}
