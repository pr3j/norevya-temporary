import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import 'package:norevya/domain/entities/journal_entry.dart';
import 'package:norevya/presentation/common_widgets/book_picker_dialog.dart';
import 'package:norevya/presentation/common_widgets/confirm_delete_dialog.dart';
import 'package:norevya/presentation/common_widgets/empty_state.dart';
import 'package:norevya/presentation/common_widgets/norevya_app_bar.dart';
import 'package:norevya/presentation/common_widgets/norevya_scaffold.dart';
import 'package:norevya/presentation/common_widgets/primary_action_button.dart';
import 'package:norevya/presentation/common_widgets/section_header.dart';
import 'package:norevya/presentation/journal/controllers/journal_entry_controller.dart';
import 'package:norevya/presentation/journal/reflection_prompts.dart';
import 'package:norevya/providers/repository_providers.dart';
import 'package:norevya/theme/spacing.dart';

/// entryId == null means "new entry". initialBody pre-fills the body field
/// (used when Home's daily prompt links here).
class JournalEntryEditorScreen extends ConsumerStatefulWidget {
  const JournalEntryEditorScreen({super.key, this.entryId, this.initialBody});
  final String? entryId;
  final String? initialBody;

  @override
  ConsumerState<JournalEntryEditorScreen> createState() => _JournalEntryEditorScreenState();
}

class _JournalEntryEditorScreenState extends ConsumerState<JournalEntryEditorScreen> {
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  final _pageController = TextEditingController();
  String? _linkedBookId;
  String? _linkedBookTitle;
  DateTime? _createdAt;
  bool _initializedFromEntry = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialBody != null) _bodyController.text = widget.initialBody!;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _loadFromEntry(JournalEntry entry) {
    _titleController.text = entry.title;
    _bodyController.text = entry.body;
    _pageController.text = entry.pageNumber?.toString() ?? '';
    _linkedBookId = entry.bookId;
    _createdAt = entry.createdAt;
    _initializedFromEntry = true;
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

  void _insertPrompt(String prompt) {
    final current = _bodyController.text;
    _bodyController.text = current.trim().isEmpty ? '$prompt\n' : '$current\n\n$prompt\n';
    _bodyController.selection = TextSelection.collapsed(offset: _bodyController.text.length);
  }

  Future<void> _save() async {
    if (_titleController.text.trim().isEmpty && _bodyController.text.trim().isEmpty) return;
    final now = DateTime.now();
    final title = _titleController.text.trim().isEmpty
        ? 'Reflection — ${DateFormat.yMMMd().format(now)}'
        : _titleController.text.trim();
    final entry = JournalEntry(
      id: widget.entryId ?? const Uuid().v4(),
      title: title,
      body: _bodyController.text.trim(),
      bookId: _linkedBookId,
      pageNumber: int.tryParse(_pageController.text.trim()),
      createdAt: _createdAt ?? now,
      updatedAt: now,
    );
    final success = await ref.read(journalEntryControllerProvider.notifier).save(entry);
    if (success && mounted) context.pop();
  }

  Future<void> _delete() async {
    if (widget.entryId == null) return;
    final confirmed = await ConfirmDeleteDialog.show(context, itemName: 'this entry');
    if (!confirmed) return;
    final success = await ref.read(journalEntryControllerProvider.notifier).delete(widget.entryId!);
    if (success && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.entryId != null) {
      final entryAsync = ref.watch(journalEntryByIdStreamProvider(widget.entryId!));
      return entryAsync.when(
        data: (entry) {
          if (entry == null) {
            return NorevyaScaffold(
              appBar: const NorevyaAppBar(title: 'Journal entry', showAiAction: false, showSettingsAction: false),
              body: const EmptyState(
                icon: Icons.edit_note_outlined,
                title: 'Not found',
                message: 'This entry may have been deleted.',
              ),
            );
          }
          if (!_initializedFromEntry) _loadFromEntry(entry);
          return _buildScaffold(context);
        },
        loading: () => const NorevyaScaffold(
          appBar: NorevyaAppBar(title: 'Journal entry', showAiAction: false, showSettingsAction: false),
          body: Center(child: CircularProgressIndicator()),
        ),
        error: (error, stackTrace) => NorevyaScaffold(
          appBar: const NorevyaAppBar(title: 'Journal entry', showAiAction: false, showSettingsAction: false),
          body: Center(child: Text('Could not load this entry: $error')),
        ),
      );
    }
    return _buildScaffold(context);
  }

  Widget _buildScaffold(BuildContext context) {
    final saveState = ref.watch(journalEntryControllerProvider);
    final theme = Theme.of(context);

    Widget linkedBookChip;
    if (_linkedBookId == null) {
      linkedBookChip = const SizedBox.shrink();
    } else if (_linkedBookTitle != null) {
      linkedBookChip = Chip(
        label: Text(_linkedBookTitle!),
        onDeleted: () => setState(() {
          _linkedBookId = null;
          _linkedBookTitle = null;
        }),
      );
    } else {
      final bookAsync = ref.watch(bookByIdStreamProvider(_linkedBookId!));
      linkedBookChip = bookAsync.when(
        data: (book) => book == null
            ? const SizedBox.shrink()
            : Chip(label: Text(book.title), onDeleted: () => setState(() => _linkedBookId = null)),
        loading: () => const SizedBox.shrink(),
        error: (e, st) => const SizedBox.shrink(),
      );
    }

    return NorevyaScaffold(
      appBar: NorevyaAppBar(
        title: widget.entryId == null ? 'New reflection' : 'Edit reflection',
        showAiAction: false,
        showSettingsAction: false,
        extraActions: widget.entryId != null
            ? [IconButton(tooltip: 'Delete', icon: const Icon(Icons.delete_outline), onPressed: _delete)]
            : null,
      ),
      body: ListView(
        children: [
          const SizedBox(height: NorevyaSpacing.md),
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(labelText: 'Title (optional)'),
          ),
          const SizedBox(height: NorevyaSpacing.md),
          Wrap(
            spacing: NorevyaSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              linkedBookChip,
              ActionChip(
                avatar: const Icon(Icons.menu_book_outlined, size: 16),
                label: Text(_linkedBookId == null ? 'Link a book' : 'Change book'),
                onPressed: _pickBook,
              ),
            ],
          ),
          if (_linkedBookId != null) ...[
            const SizedBox(height: NorevyaSpacing.md),
            TextField(
              controller: _pageController,
              decoration: const InputDecoration(labelText: 'Page number (optional)'),
              keyboardType: TextInputType.number,
            ),
          ],
          const SectionHeader(title: 'Need a prompt?'),
          Wrap(
            spacing: NorevyaSpacing.sm,
            runSpacing: NorevyaSpacing.sm,
            children: [
              for (final prompt in reflectionPrompts)
                ActionChip(label: Text(prompt), onPressed: () => _insertPrompt(prompt)),
            ],
          ),
          const SizedBox(height: NorevyaSpacing.md),
          TextField(
            controller: _bodyController,
            decoration: const InputDecoration(hintText: 'What stayed with you?', alignLabelWithHint: true),
            maxLines: 10,
            minLines: 6,
          ),
          const SizedBox(height: NorevyaSpacing.lg),
          if (saveState.hasError)
            Padding(
              padding: const EdgeInsets.only(bottom: NorevyaSpacing.md),
              child: Text('Could not save: ${saveState.error}', style: TextStyle(color: theme.colorScheme.error)),
            ),
          PrimaryActionButton(
            label: saveState.isLoading ? 'Saving...' : 'Save',
            onPressed: saveState.isLoading ? null : _save,
          ),
          const SizedBox(height: NorevyaSpacing.xxl),
        ],
      ),
    );
  }
}
