import 'package:flutter/material.dart';
import 'package:norevya/domain/entities/mood.dart';
import 'package:norevya/theme/spacing.dart';

class MoodSelector extends StatelessWidget {
  const MoodSelector({super.key, required this.selected, required this.onChanged, this.label});

  final ReadingMood? selected;
  final ValueChanged<ReadingMood?> onChanged;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null)
          Padding(
            padding: const EdgeInsets.only(bottom: NorevyaSpacing.xs),
            child: Text(label!, style: Theme.of(context).textTheme.labelLarge),
          ),
        Wrap(
          spacing: NorevyaSpacing.sm,
          runSpacing: NorevyaSpacing.sm,
          children: [
            for (final mood in ReadingMood.values)
              ChoiceChip(
                label: Text(mood.label),
                selected: selected == mood,
                onSelected: (isSelected) => onChanged(isSelected ? mood : null),
              ),
          ],
        ),
      ],
    );
  }
}
