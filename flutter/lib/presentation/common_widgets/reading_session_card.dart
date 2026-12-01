import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:norevya/domain/entities/reading_session.dart';
import 'package:norevya/theme/spacing.dart';

class ReadingSessionCard extends StatelessWidget {
  const ReadingSessionCard({super.key, required this.session});
  final ReadingSession session;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final duration = session.durationMinutes;
    final subtitleParts = <String>[
      DateFormat.yMMMd().format(session.startTime),
      if (session.pagesRead != null) '${session.pagesRead} pages',
      if (session.moodAfter != null) session.moodAfter!.label,
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: NorevyaSpacing.xs),
      child: Row(
        children: [
          Icon(Icons.timer_outlined, size: 20, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: NorevyaSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(duration != null ? '$duration min' : 'In progress', style: theme.textTheme.bodyMedium),
                Text(
                  subtitleParts.join(' · '),
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                if (session.note != null && session.note!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(session.note!, style: theme.textTheme.bodySmall),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
