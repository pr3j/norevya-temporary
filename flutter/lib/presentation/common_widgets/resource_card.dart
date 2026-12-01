import 'package:flutter/material.dart';
import 'package:norevya/domain/entities/resource.dart';

class ResourceCard extends StatelessWidget {
  const ResourceCard({super.key, required this.resource, this.onToggleCompleted, this.onTap, this.onDelete});
  final Resource resource;
  final ValueChanged<bool>? onToggleCompleted;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  IconData get _icon => switch (resource.type) {
        ResourceType.article => Icons.article_outlined,
        ResourceType.website => Icons.language_outlined,
        ResourceType.youtubeVideo => Icons.play_circle_outline,
        ResourceType.podcast => Icons.podcasts_outlined,
        ResourceType.onlineBook => Icons.menu_book_outlined,
        ResourceType.course => Icons.school_outlined,
        ResourceType.pdf => Icons.picture_as_pdf_outlined,
        ResourceType.other => Icons.link,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        leading: Checkbox(
          value: resource.completed,
          onChanged: onToggleCompleted == null ? null : (v) => onToggleCompleted!(v ?? false),
        ),
        title: Text(
          resource.title,
          style: resource.completed
              ? theme.textTheme.bodyMedium?.copyWith(decoration: TextDecoration.lineThrough)
              : theme.textTheme.bodyMedium,
        ),
        subtitle: Row(
          children: [
            Icon(_icon, size: 14, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: 4),
            Text(resource.type.label, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ],
        ),
        trailing: onDelete == null
            ? null
            : IconButton(tooltip: 'Delete', icon: const Icon(Icons.delete_outline), onPressed: onDelete),
      ),
    );
  }
}
