import 'dart:io';

import 'package:flutter/material.dart';
import 'package:norevya/domain/entities/book.dart';
import 'package:norevya/presentation/common_widgets/book_status_chip.dart';
import 'package:norevya/theme/radius.dart';
import 'package:norevya/theme/spacing.dart';

class BookCard extends StatelessWidget {
  const BookCard({super.key, required this.book, this.onDelete, this.onTap});
  final Book book;
  final VoidCallback? onDelete;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(NorevyaSpacing.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: NorevyaRadius.smRadius,
                child: book.coverPath != null
                    ? Image.file(File(book.coverPath!), width: 56, height: 76, fit: BoxFit.cover)
                    : Container(
                        width: 56,
                        height: 76,
                        color: theme.colorScheme.surfaceContainerHigh,
                        child: Icon(Icons.menu_book_outlined, color: theme.colorScheme.onSurfaceVariant),
                      ),
              ),
              const SizedBox(width: NorevyaSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(book.title, style: theme.textTheme.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                    if (book.authors.isNotEmpty)
                      Text(
                        book.authors.join(', '),
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    const SizedBox(height: NorevyaSpacing.xs),
                    BookStatusChip(status: book.status),
                  ],
                ),
              ),
              if (onDelete != null)
                IconButton(tooltip: 'Delete', icon: const Icon(Icons.delete_outline), onPressed: onDelete),
            ],
          ),
        ),
      ),
    );
  }
}
