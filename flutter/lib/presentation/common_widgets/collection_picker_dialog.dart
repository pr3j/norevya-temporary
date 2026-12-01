import 'package:flutter/material.dart';
import 'package:norevya/domain/entities/collection.dart';

class CollectionPickerDialog extends StatefulWidget {
  const CollectionPickerDialog({super.key, required this.allCollections, required this.initiallySelectedIds});

  final List<Collection> allCollections;
  final Set<String> initiallySelectedIds;

  static Future<Set<String>?> show(
    BuildContext context, {
    required List<Collection> allCollections,
    required Set<String> initiallySelectedIds,
  }) {
    return showDialog<Set<String>>(
      context: context,
      builder: (context) =>
          CollectionPickerDialog(allCollections: allCollections, initiallySelectedIds: initiallySelectedIds),
    );
  }

  @override
  State<CollectionPickerDialog> createState() => _CollectionPickerDialogState();
}

class _CollectionPickerDialogState extends State<CollectionPickerDialog> {
  late final Set<String> _selected = {...widget.initiallySelectedIds};

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Collections'),
      content: SizedBox(
        width: double.maxFinite,
        child: widget.allCollections.isEmpty
            ? const Text('No collections yet. Create one from My Books → Collections.')
            : ListView(
                shrinkWrap: true,
                children: [
                  for (final collection in widget.allCollections)
                    CheckboxListTile(
                      title: Text(collection.name),
                      value: _selected.contains(collection.id),
                      onChanged: (checked) => setState(() {
                        if (checked ?? false) {
                          _selected.add(collection.id);
                        } else {
                          _selected.remove(collection.id);
                        }
                      }),
                    ),
                ],
              ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.of(context).pop(_selected), child: const Text('Save')),
      ],
    );
  }
}
