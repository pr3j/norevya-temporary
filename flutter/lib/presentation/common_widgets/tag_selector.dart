import 'package:flutter/material.dart';
import 'package:norevya/domain/entities/tag.dart';
import 'package:norevya/theme/spacing.dart';

/// A dumb, controlled component: it renders the given tags and reports
/// intent (toggle / create) upward. It has no idea a database exists.
class TagSelector extends StatefulWidget {
  const TagSelector({
    super.key,
    required this.allTags,
    required this.selectedTagIds,
    required this.onToggle,
    required this.onCreateNew,
  });

  final List<Tag> allTags;
  final Set<String> selectedTagIds;
  final ValueChanged<Tag> onToggle;
  final ValueChanged<String> onCreateNew;

  @override
  State<TagSelector> createState() => _TagSelectorState();
}

class _TagSelectorState extends State<TagSelector> {
  final _newTagController = TextEditingController();

  @override
  void dispose() {
    _newTagController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: NorevyaSpacing.sm,
      runSpacing: NorevyaSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final tag in widget.allTags)
          FilterChip(
            label: Text(tag.name),
            selected: widget.selectedTagIds.contains(tag.id),
            onSelected: (_) => widget.onToggle(tag),
          ),
        SizedBox(
          width: 140,
          child: TextField(
            controller: _newTagController,
            decoration: const InputDecoration(hintText: '+ New tag', isDense: true),
            onSubmitted: (value) {
              final trimmed = value.trim();
              if (trimmed.isEmpty) return;
              widget.onCreateNew(trimmed);
              _newTagController.clear();
            },
          ),
        ),
      ],
    );
  }
}
