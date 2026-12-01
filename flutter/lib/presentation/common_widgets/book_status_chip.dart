import 'package:flutter/material.dart';
import 'package:norevya/domain/entities/book.dart';
import 'package:norevya/theme/radius.dart';
import 'package:norevya/theme/spacing.dart';

class BookStatusChip extends StatelessWidget {
  const BookStatusChip({super.key, required this.status});
  final BookStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: NorevyaSpacing.sm, vertical: 2),
      decoration: BoxDecoration(color: scheme.secondaryContainer, borderRadius: NorevyaRadius.pillRadius),
      child: Text(
        status.label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onSecondaryContainer),
      ),
    );
  }
}
