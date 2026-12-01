import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:norevya/domain/entities/book.dart';
import 'package:norevya/providers/repository_providers.dart';
import 'package:norevya/theme/spacing.dart';

class BookPickerDialog extends ConsumerStatefulWidget {
  const BookPickerDialog({super.key});

  static Future<Book?> show(BuildContext context) {
    return showDialog<Book?>(context: context, builder: (context) => const BookPickerDialog());
  }

  @override
  ConsumerState<BookPickerDialog> createState() => _BookPickerDialogState();
}

class _BookPickerDialogState extends ConsumerState<BookPickerDialog> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final booksAsync = ref.watch(booksStreamProvider(searchQuery: _query.isEmpty ? null : _query));

    return AlertDialog(
      title: const Text('Link a book'),
      content: SizedBox(
        width: double.maxFinite,
        height: 400,
        child: Column(
          children: [
            TextField(
              autofocus: true,
              decoration: const InputDecoration(hintText: 'Search your books', prefixIcon: Icon(Icons.search)),
              onChanged: (value) => setState(() => _query = value),
            ),
            const SizedBox(height: NorevyaSpacing.sm),
            Expanded(
              child: booksAsync.when(
                data: (books) => books.isEmpty
                    ? const Center(child: Text('No books found'))
                    : ListView.builder(
                        itemCount: books.length,
                        itemBuilder: (context, index) {
                          final book = books[index];
                          return ListTile(
                            title: Text(book.title),
                            subtitle: book.authors.isNotEmpty ? Text(book.authors.join(', ')) : null,
                            onTap: () => Navigator.of(context).pop(book),
                          );
                        },
                      ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stackTrace) => Center(child: Text('Could not load books: $error')),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
      ],
    );
  }
}
