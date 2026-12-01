import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:norevya/domain/entities/book.dart';
import 'package:norevya/presentation/common_widgets/norevya_app_bar.dart';
import 'package:norevya/presentation/common_widgets/norevya_scaffold.dart';
import 'package:norevya/presentation/common_widgets/primary_action_button.dart';
import 'package:norevya/presentation/my_books/barcode_scanner_screen.dart';
import 'package:norevya/presentation/my_books/controllers/add_book_controller.dart';
import 'package:norevya/providers/service_providers.dart';
import 'package:norevya/theme/radius.dart';
import 'package:norevya/theme/spacing.dart';

class AddBookScreen extends ConsumerStatefulWidget {
  const AddBookScreen({super.key});

  @override
  ConsumerState<AddBookScreen> createState() => _AddBookScreenState();
}

class _AddBookScreenState extends ConsumerState<AddBookScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _subtitleController = TextEditingController();
  final _authorsController = TextEditingController();
  final _isbnController = TextEditingController();
  final _languageController = TextEditingController();
  final _pageCountController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _notesController = TextEditingController();

  BookFormat _format = BookFormat.physical;
  BookStatus _status = BookStatus.wantToRead;
  double _rating = 0;
  String? _coverPath;

  @override
  void dispose() {
    _titleController.dispose();
    _subtitleController.dispose();
    _authorsController.dispose();
    _isbnController.dispose();
    _languageController.dispose();
    _pageCountController.dispose();
    _descriptionController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickCover() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked == null) return;
    final savedPath = await ref.read(fileStorageServiceProvider).saveCoverImage(File(picked.path));
    if (!mounted) return;
    setState(() => _coverPath = savedPath);
  }

  Future<void> _scanIsbn() async {
    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (context) => const BarcodeScannerScreen()),
    );
    if (result != null && mounted) {
      setState(() => _isbnController.text = result);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final authorNames =
        _authorsController.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    final pageCount = int.tryParse(_pageCountController.text.trim());
    String? emptyToNull(String value) => value.trim().isEmpty ? null : value.trim();

    final success = await ref.read(addBookControllerProvider.notifier).submit(
          title: _titleController.text,
          subtitle: emptyToNull(_subtitleController.text),
          authorNames: authorNames,
          format: _format,
          status: _status,
          language: emptyToNull(_languageController.text),
          pageCount: pageCount,
          description: emptyToNull(_descriptionController.text),
          notes: emptyToNull(_notesController.text),
          rating: _rating == 0 ? null : _rating,
          coverPath: _coverPath,
          isbn: emptyToNull(_isbnController.text),
        );

    if (success && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final addState = ref.watch(addBookControllerProvider);
    final theme = Theme.of(context);

    return NorevyaScaffold(
      appBar: const NorevyaAppBar(title: 'Add a book', showAiAction: false, showSettingsAction: false),
      body: Form(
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
            const SizedBox(height: NorevyaSpacing.lg),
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
            TextFormField(
              controller: _isbnController,
              decoration: InputDecoration(
                labelText: 'ISBN',
                suffixIcon: IconButton(
                  tooltip: 'Scan barcode',
                  icon: const Icon(Icons.qr_code_scanner),
                  onPressed: _scanIsbn,
                ),
              ),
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
                  child: DropdownButtonFormField<BookStatus>(
                    initialValue: _status,
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: BookStatus.values.map((s) => DropdownMenuItem(value: s, child: Text(s.label))).toList(),
                    onChanged: (value) => setState(() => _status = value ?? _status),
                  ),
                ),
              ],
            ),
            const SizedBox(height: NorevyaSpacing.md),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _languageController,
                    decoration: const InputDecoration(labelText: 'Language'),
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
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: 'Description'),
              maxLines: 3,
            ),
            const SizedBox(height: NorevyaSpacing.md),
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(labelText: 'Your notes'),
              maxLines: 3,
            ),
            const SizedBox(height: NorevyaSpacing.md),
            Text('Personal rating: ${_rating == 0 ? "Not rated" : _rating.toStringAsFixed(1)}'),
            Slider(
              value: _rating,
              min: 0,
              max: 5,
              divisions: 10,
              label: _rating.toStringAsFixed(1),
              onChanged: (value) => setState(() => _rating = value),
            ),
            const SizedBox(height: NorevyaSpacing.lg),
            if (addState.hasError)
              Padding(
                padding: const EdgeInsets.only(bottom: NorevyaSpacing.md),
                child: Text(
                  'Could not save this book: ${addState.error}',
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            PrimaryActionButton(
              label: addState.isLoading ? 'Saving...' : 'Save book',
              onPressed: addState.isLoading ? null : _submit,
            ),
            const SizedBox(height: NorevyaSpacing.xxl),
          ],
        ),
      ),
    );
  }
}
