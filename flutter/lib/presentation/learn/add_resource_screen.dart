import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:norevya/domain/entities/resource.dart';
import 'package:norevya/presentation/common_widgets/book_picker_dialog.dart';
import 'package:norevya/presentation/common_widgets/norevya_app_bar.dart';
import 'package:norevya/presentation/common_widgets/norevya_scaffold.dart';
import 'package:norevya/presentation/common_widgets/primary_action_button.dart';
import 'package:norevya/presentation/learn/controllers/resource_controller.dart';
import 'package:norevya/theme/spacing.dart';

class AddResourceScreen extends ConsumerStatefulWidget {
  const AddResourceScreen({super.key, required this.learningGoalId});
  final String learningGoalId;

  @override
  ConsumerState<AddResourceScreen> createState() => _AddResourceScreenState();
}

class _AddResourceScreenState extends ConsumerState<AddResourceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _urlController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _creatorController = TextEditingController();
  ResourceType _type = ResourceType.article;
  String? _linkedBookId;
  String? _linkedBookTitle;

  @override
  void dispose() {
    _titleController.dispose();
    _urlController.dispose();
    _descriptionController.dispose();
    _creatorController.dispose();
    super.dispose();
  }

  Future<void> _pickBook() async {
    final book = await BookPickerDialog.show(context);
    if (book != null) {
      setState(() {
        _linkedBookId = book.id;
        _linkedBookTitle = book.title;
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    String? emptyToNull(String value) => value.trim().isEmpty ? null : value.trim();

    final success = await ref.read(resourceControllerProvider.notifier).create(
          title: _titleController.text.trim(),
          url: _urlController.text.trim(),
          type: _type,
          description: emptyToNull(_descriptionController.text),
          creator: emptyToNull(_creatorController.text),
          learningGoalId: widget.learningGoalId,
          bookId: _linkedBookId,
        );
    if (success && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(resourceControllerProvider);
    final theme = Theme.of(context);

    return NorevyaScaffold(
      appBar: const NorevyaAppBar(title: 'Add resource', showAiAction: false, showSettingsAction: false),
      body: Form(
        key: _formKey,
        child: ListView(
          children: [
            const SizedBox(height: NorevyaSpacing.md),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Title *'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Title is required' : null,
            ),
            const SizedBox(height: NorevyaSpacing.md),
            TextFormField(
              controller: _urlController,
              decoration: const InputDecoration(labelText: 'URL *'),
              keyboardType: TextInputType.url,
              validator: (v) => (v == null || v.trim().isEmpty) ? 'A link is required' : null,
            ),
            const SizedBox(height: NorevyaSpacing.md),
            DropdownButtonFormField<ResourceType>(
              initialValue: _type,
              decoration: const InputDecoration(labelText: 'Type'),
              items: ResourceType.values.map((t) => DropdownMenuItem(value: t, child: Text(t.label))).toList(),
              onChanged: (v) => setState(() => _type = v ?? _type),
            ),
            const SizedBox(height: NorevyaSpacing.md),
            TextFormField(
              controller: _creatorController,
              decoration: const InputDecoration(labelText: 'Creator or author (optional)'),
            ),
            const SizedBox(height: NorevyaSpacing.md),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: 'Description (optional)'),
              maxLines: 3,
            ),
            const SizedBox(height: NorevyaSpacing.md),
            Wrap(
              spacing: NorevyaSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (_linkedBookId != null)
                  Chip(
                    label: Text(_linkedBookTitle ?? 'Linked book'),
                    onDeleted: () => setState(() {
                      _linkedBookId = null;
                      _linkedBookTitle = null;
                    }),
                  ),
                ActionChip(
                  avatar: const Icon(Icons.menu_book_outlined, size: 16),
                  label: Text(_linkedBookId == null ? 'Link a book (optional)' : 'Change book'),
                  onPressed: _pickBook,
                ),
              ],
            ),
            const SizedBox(height: NorevyaSpacing.lg),
            if (state.hasError)
              Padding(
                padding: const EdgeInsets.only(bottom: NorevyaSpacing.md),
                child: Text('Could not save this resource: ${state.error}', style: TextStyle(color: theme.colorScheme.error)),
              ),
            PrimaryActionButton(
              label: state.isLoading ? 'Saving...' : 'Save resource',
              onPressed: state.isLoading ? null : _submit,
            ),
            const SizedBox(height: NorevyaSpacing.xxl),
          ],
        ),
      ),
    );
  }
}
