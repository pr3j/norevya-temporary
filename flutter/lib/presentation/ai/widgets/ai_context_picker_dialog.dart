import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:norevya/domain/entities/book.dart';
import 'package:norevya/domain/entities/learning_goal.dart';
import 'package:norevya/providers/repository_providers.dart';

class AiContextPickerResult {
  const AiContextPickerResult({required this.books, required this.goal});
  final List<Book> books;
  final LearningGoal? goal;
}

class AiContextPickerDialog extends ConsumerStatefulWidget {
  const AiContextPickerDialog({super.key, required this.initialBooks, required this.initialGoal});
  final List<Book> initialBooks;
  final LearningGoal? initialGoal;

  static Future<AiContextPickerResult?> show(
    BuildContext context, {
    required List<Book> initialBooks,
    required LearningGoal? initialGoal,
  }) {
    return showDialog<AiContextPickerResult>(
      context: context,
      builder: (context) => AiContextPickerDialog(initialBooks: initialBooks, initialGoal: initialGoal),
    );
  }

  @override
  ConsumerState<AiContextPickerDialog> createState() => _AiContextPickerDialogState();
}

class _AiContextPickerDialogState extends ConsumerState<AiContextPickerDialog> {
  late Set<String> _selectedBookIds = widget.initialBooks.map((b) => b.id).toSet();
  String? _selectedGoalId;
  String _bookQuery = '';

  @override
  void initState() {
    super.initState();
    _selectedGoalId = widget.initialGoal?.id;
  }

  Future<void> _confirm() async {
    final allBooks = await ref.read(bookRepositoryProvider).watchAll().first;
    final selectedBooks = allBooks.where((b) => _selectedBookIds.contains(b.id)).toList();
    LearningGoal? selectedGoal;
    if (_selectedGoalId != null) {
      selectedGoal = await ref.read(learningGoalRepositoryProvider).watchById(_selectedGoalId!).first;
    }
    if (mounted) {
      Navigator.of(context).pop(AiContextPickerResult(books: selectedBooks, goal: selectedGoal));
    }
  }

  @override
  Widget build(BuildContext context) {
    final booksAsync = ref.watch(booksStreamProvider(searchQuery: _bookQuery.isEmpty ? null : _bookQuery));
    final goalsAsync = ref.watch(learningGoalsStreamProvider);

    return AlertDialog(
      title: const Text('Add context'),
      content: SizedBox(
        width: double.maxFinite,
        height: 420,
        child: DefaultTabController(
          length: 2,
          child: Column(
            children: [
              const TabBar(tabs: [Tab(text: 'Books'), Tab(text: 'Learning goal')]),
              Expanded(
                child: TabBarView(
                  children: [
                    Column(
                      children: [
                        TextField(
                          decoration: const InputDecoration(hintText: 'Search books', prefixIcon: Icon(Icons.search)),
                          onChanged: (v) => setState(() => _bookQuery = v),
                        ),
                        Expanded(
                          child: booksAsync.when(
                            data: (books) => ListView(
                              children: [
                                for (final book in books)
                                  CheckboxListTile(
                                    title: Text(book.title),
                                    value: _selectedBookIds.contains(book.id),
                                    onChanged: (checked) => setState(() {
                                      if (checked ?? false) {
                                        _selectedBookIds.add(book.id);
                                      } else {
                                        _selectedBookIds.remove(book.id);
                                      }
                                    }),
                                  ),
                              ],
                            ),
                            loading: () => const Center(child: CircularProgressIndicator()),
                            error: (e, st) => Center(child: Text('$e')),
                          ),
                        ),
                      ],
                    ),
                    goalsAsync.when(
                      data: (goals) => ListView(
                        children: [
                          RadioListTile<String?>(
                            title: const Text('None'),
                            value: null,
                            groupValue: _selectedGoalId,
                            onChanged: (v) => setState(() => _selectedGoalId = v),
                          ),
                          for (final goal in goals)
                            RadioListTile<String?>(
                              title: Text(goal.title),
                              value: goal.id,
                              groupValue: _selectedGoalId,
                              onChanged: (v) => setState(() => _selectedGoalId = v),
                            ),
                        ],
                      ),
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (e, st) => Center(child: Text('$e')),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        FilledButton(onPressed: _confirm, child: const Text('Add')),
      ],
    );
  }
}
