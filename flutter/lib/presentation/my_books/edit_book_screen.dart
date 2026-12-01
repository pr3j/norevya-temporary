import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:norevya/domain/entities/book.dart';
import 'package:norevya/presentation/common_widgets/empty_state.dart';
import 'package:norevya/presentation/common_widgets/norevya_app_bar.dart';
import 'package:norevya/presentation/common_widgets/norevya_scaffold.dart';
import 'package:norevya/presentation/common_widgets/primary_action_button.dart';
import 'package:norevya/presentation/common_widgets/section_header.dart';
import 'package:norevya/presentation/my_books/barcode_scanner_screen.dart';
import 'package:norevya/presentation/my_books/controllers/edit_book_controller.dart';
import 'package:norevya/providers/repository_providers.dart';
import 'package:norevya/providers/service_providers.dart';
import 'package:norevya/theme/radius.dart';
import 'package:norevya/theme/spacing.dart';

class EditBookScreen extends ConsumerStatefulWidget {
  const EditBookScreen({super.key, required this.bookId});
  final String bookId;

  @override
  ConsumerState<EditBookScreen> createState() => _EditBookScreenState();
}

class _EditBookScreenState extends ConsumerState<EditBookScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _subtitleController = TextEditingController();
  final _authorsController = TextEditingController();
  final _isbnController = TextEditingController();
  final _editionController = TextEditingController();
  final _publisherController = TextEditingController();
  final _publicationYearController = TextEditingController();
  final _pageCountController = TextEditingController();
  final _languageController = TextEditingController();
  final _estimatedMinutesController = TextEditingController();
  final _locationController = TextEditingController();
  final _availabilityLinkController = TextEditingController();
  final _purchaseLinkController = TextEditingController();
  final _descriptionController = TextEditingController();

  BookFormat _format = BookFormat.physical;
  BookDifficulty? _difficulty;
  bool _recommendationEligible = true;
  String? _coverPath;
  String? _loadedBookId;

  @override
  void dispose() {
    _titleController.dispose();
    _subtitleController.dispose();
    _authorsController.dispose();
    _isbnController.dispose();
    _editionController.dispose();
    _publisherController.dispose();
    _publicationYearController.dispose();
    _pageCountController.dispose();
    _languageController.dispose();
    _estimatedMinutesController.dispose();
    _locationController.dispose();
    _availabilityLinkController.dispose();
    _purchaseLinkController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // Populated once per loaded book (guarded by _loadedBookId) so we don't
  // clobber active typing every time the underlying stream re-emits.
  void _loadFromBook(Book book) {
    _titleController.text = book.title;
    _subtitleController.text = book.subtitle ?? '';
    _authorsController.text = book.authors.join(', ');
    _isbnController.text = book.isbn ?? '';
    _editionController.text = book.edition ?? '';
    _publisherController.text = book.publisher ?? '';
    _publicationYearController.text = book.publicationYear?.toString() ?? '';
    _pageCountController.text = book.pageCount?.toString() ?? '';
    _languageController.text = book.language ?? '';
    _estimatedMinutesController.text = book.estimatedReadingMinutes?.toString() ?? '';
    _locationController.text = book.location ?? '';
    _availabilityLinkController.text = book.availabilityLink ?? '';
    _purchaseLinkController.text = book.purchaseLink ?? '';
    _descriptionController.text = book.description ?? '';
    _format = book.format;
    _difficulty = book.difficulty;
    _recommendationEligible = book.recommendationEligible;
    _coverPath = book.coverPath;
    _loadedBookId = book.id;
  }

  Future<void> _pickCover() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked == null) return;
    final savedPath = await ref.read(fileStorageServiceProvider).saveCoverImage(File(picked.path));
    if (!mounted) return;
    setState(() => _coverPath = savedPath);
  }

  Future<void> _submit(Book original) async {
    if (!_formKey.currentState!.validate()) return;
    String? emptyToNull(String value) => value.trim().isEmpty ? null : value.trim();
    final authorNames =
        _authorsController.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

    // copyWith from the currently loaded book, so fields this form doesn't
    // touch (status, progress, rating, notes, favorite, doNotRecommend,
    // dates, tags, collections) are preserved exactly as Book Details left them.
    final updated = original.copyWith(
      title: _titleController.text.trim(),
      subtitle: emptyToNull(_subtitleController.text),
      authors: authorNames,
      isbn: emptyToNull(_isbnController.text),
      edition: emptyToNull(_editionController.text),
      publisher: emptyToNull(_publisherController.text),
      publicationYear: int.tryParse(_publicationYearController.text.trim()),
      pageCount: int.tryParse(_pageCountController.text.trim()),
      language: emptyToNull(_languageController.text),
      estimatedReadingMinutes: int.tryParse(_estimatedMinutesController.text.trim()),
      location: emptyToNull(_locationController.text),
      availabilityLink: emptyToNull(_availabilityLinkController.text),
      purchaseLink: emptyToNull(_purchaseLinkController.text),
      description: emptyToNull(_descriptionController.text),
      format: _format,
      difficulty: _difficulty,
      recommendationEligible: _recommendationEligible,
      coverPath: _coverPath,
    );

    final success = await ref.read(editBookControllerProvider.notifier).submit(updated);
    if (success && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final bookAsync = ref.watch(bookByIdStreamProvider(widget.bookId));
    final editState = ref.watch(editBookControllerProvider);
    final theme = Theme.of(context);

    return NorevyaScaffold(
      appBar: const NorevyaAppBar(title: 'Edit book', showAiAction: false, showSettingsAction: false),
      body: bookAsync.when(
        data: (book) {
          if (book == null) {
            return const EmptyState(
              icon: Icons.menu_book_outlined,
              title: 'Not found',
              message: 'This book may have been deleted.',
            );
          }

          if (_loadedBookId != book.id) {
            _loadFromBook(book);
          }

          return Form(
            key: _formKey,
            child: ListView(
              children: [
                const SizedBox(height: NorevyaSpacing.md),
                Center(
                  child: Semantics(
                    button: true,
                    label: _coverPath == null ? 'Add a cover photo' : 'Change cover photo',
                    child: GestureDetector(
                      onTap: _pickCover,
                      child: Container(
                        width: 96,
                        height: 128,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHigh,
                          borderRadius: NorevyaRadius.mdRadius,
                          border: Border.all(color: theme.colorScheme.outlineVariant),
                          image: _coverPath != null
                              ? DecorationImage(image: FileImage(File(_coverPath!)), fit: BoxFit.cover)
                              : null,
                        ),
                        child: _coverPath == null
                            ? Icon(Icons.add_photo_alternate_outlined, color: theme.colorScheme.onSurfaceVariant)
                            : null,
                      ),
                    ),
                  ),
                ),
                const SectionHeader(title: 'Basics'),
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(labelText: 'Title *'),
                  validator: (value) => (value == null || value.trim().isEmpty) ? 'Title is required' : null,
                ),
                const SizedBox(height: NorevyaSpacing.md),
                TextFormField(
                  controller: _subtitleController,
                  decoration: const InputDecoration(labelText: 'Subtitle'),
                ),
                const SizedBox(height: NorevyaSpacing.md),
                TextFormField(
                  controller: _authorsController,
                  decoration: const InputDecoration(labelText: 'Authors (comma separated)'),
                ),
                const SizedBox(height: NorevyaSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<BookFormat>(
                        initialValue: _format,
                        decoration: const InputDecoration(labelText: 'Format'),
                        items: BookFormat.values.map((f) => DropdownMenuItem(value: f, child: Text(f.label))).toList(),
                        onChanged: (value) => setState(() => _format = value ?? _format),
                      ),
                    ),
                    const SizedBox(width: NorevyaSpacing.md),
                    Expanded(
                      child: DropdownButtonFormField<BookDifficulty?>(
                        initialValue: _difficulty,
                        decoration: const InputDecoration(labelText: 'Difficulty'),
                        items: [
                          const DropdownMenuItem(value: null, child: Text('Not set')),
                          for (final d in BookDifficulty.values) DropdownMenuItem(value: d, child: Text(d.label)),
                        ],
                        onChanged: (value) => setState(() => _difficulty = value),
                      ),
                    ),
                  ],
                ),
                const SectionHeader(title: 'Catalog details'),
                TextFormField(
                  controller: _isbnController,
                  decoration: InputDecoration(
                    labelText: 'ISBN',
                    suffixIcon: IconButton(
                      tooltip: 'Scan barcode',
                      icon: const Icon(Icons.qr_code_scanner),
                      onPressed: () async {
                        final result = await Navigator.of(context).push<String>(
                          MaterialPageRoute(builder: (context) => const BarcodeScannerScreen()),
                        );
                        if (result != null && mounted) {
                          setState(() => _isbnController.text = result);
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(height: NorevyaSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _publisherController,
                        decoration: const InputDecoration(labelText: 'Publisher'),
                      ),
                    ),
                    const SizedBox(width: NorevyaSpacing.md),
                    Expanded(
                      child: TextFormField(
                        controller: _editionController,
                        decoration: const InputDecoration(labelText: 'Edition'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: NorevyaSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _publicationYearController,
                        decoration: const InputDecoration(labelText: 'Publication year'),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: NorevyaSpacing.md),
                    Expanded(
                      child: TextFormField(
                        controller: _pageCountController,
                        decoration: const InputDecoration(labelText: 'Page count'),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: NorevyaSpacing.md),
                TextFormField(
                  controller: _languageController,
                  decoration: const InputDecoration(labelText: 'Language'),
                ),
                const SectionHeader(title: 'Reading estimate & location'),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _estimatedMinutesController,
                        decoration: const InputDecoration(labelText: 'Estimated minutes'),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: NorevyaSpacing.md),
                    Expanded(
                      child: TextFormField(
                        controller: _locationController,
                        decoration: const InputDecoration(labelText: 'Location (e.g. shelf)'),
                      ),
                    ),
                  ],
                ),
                const SectionHeader(title: 'Links'),
                TextFormField(
                  controller: _availabilityLinkController,
                  decoration: const InputDecoration(labelText: 'Where to read or borrow (URL)'),
                  keyboardType: TextInputType.url,
                ),
                const SizedBox(height: NorevyaSpacing.md),
                TextFormField(
                  controller: _purchaseLinkController,
                  decoration: const InputDecoration(labelText: 'Where to buy (URL)'),
                  keyboardType: TextInputType.url,
                ),
                const SectionHeader(title: 'Description'),
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLines: 4,
                ),
                const SectionHeader(title: 'Recommendations'),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Eligible for Choose for Me'),
                  subtitle: const Text('Turn off to permanently exclude this book from suggestions'),
                  value: _recommendationEligible,
                  onChanged: (value) => setState(() => _recommendationEligible = value),
                ),
                const SizedBox(height: NorevyaSpacing.lg),
                if (editState.hasError)
                  Padding(
                    padding: const EdgeInsets.only(bottom: NorevyaSpacing.md),
                    child: Text(
                      'Could not save these changes: ${editState.error}',
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  ),
                PrimaryActionButton(
                  label: editState.isLoading ? 'Saving...' : 'Save changes',
                  onPressed: editState.isLoading ? null : () => _submit(book),
                ),
                const SizedBox(height: NorevyaSpacing.xxl),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(child: Text('Could not load this book: $error')),
      ),
    );
  }
}
