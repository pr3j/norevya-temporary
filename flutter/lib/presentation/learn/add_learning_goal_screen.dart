import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:norevya/domain/entities/learning_goal.dart';
import 'package:norevya/presentation/common_widgets/norevya_app_bar.dart';
import 'package:norevya/presentation/common_widgets/norevya_scaffold.dart';
import 'package:norevya/presentation/common_widgets/primary_action_button.dart';
import 'package:norevya/presentation/learn/controllers/learning_goal_controller.dart';
import 'package:norevya/theme/spacing.dart';

class AddLearningGoalScreen extends ConsumerStatefulWidget {
  const AddLearningGoalScreen({super.key});

  @override
  ConsumerState<AddLearningGoalScreen> createState() => _AddLearningGoalScreenState();
}

class _AddLearningGoalScreenState extends ConsumerState<AddLearningGoalScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _currentLevelController = TextEditingController();
  final _desiredOutcomeController = TextEditingController();
  final _weeklyMinutesController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime? _targetDate;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _currentLevelController.dispose();
    _desiredOutcomeController.dispose();
    _weeklyMinutesController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickTargetDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 90)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
    );
    if (picked != null) setState(() => _targetDate = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    String? emptyToNull(String value) => value.trim().isEmpty ? null : value.trim();
    final now = DateTime.now();

    final goal = LearningGoal(
      id: const Uuid().v4(),
      title: _titleController.text.trim(),
      description: emptyToNull(_descriptionController.text),
      currentLevel: emptyToNull(_currentLevelController.text),
      desiredOutcome: emptyToNull(_desiredOutcomeController.text),
      weeklyMinutesAvailable: int.tryParse(_weeklyMinutesController.text.trim()),
      notes: emptyToNull(_notesController.text),
      targetDate: _targetDate,
      createdAt: now,
      updatedAt: now,
    );

    final success = await ref.read(learningGoalControllerProvider.notifier).save(goal);
    if (success && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(learningGoalControllerProvider);
    final theme = Theme.of(context);

    return NorevyaScaffold(
      appBar: const NorevyaAppBar(title: 'New learning goal', showAiAction: false, showSettingsAction: false),
      body: Form(
        key: _formKey,
        child: ListView(
          children: [
            const SizedBox(height: NorevyaSpacing.md),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'What do you want to learn? *'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'A title is required' : null,
            ),
            const SizedBox(height: NorevyaSpacing.md),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: 'Why do you want to learn it?'),
              maxLines: 3,
            ),
            const SizedBox(height: NorevyaSpacing.md),
            TextFormField(
              controller: _currentLevelController,
              decoration: const InputDecoration(labelText: 'Current knowledge level'),
            ),
            const SizedBox(height: NorevyaSpacing.md),
            TextFormField(
              controller: _desiredOutcomeController,
              decoration: const InputDecoration(labelText: 'What would "done" look like?'),
            ),
            const SizedBox(height: NorevyaSpacing.md),
            TextFormField(
              controller: _weeklyMinutesController,
              decoration: const InputDecoration(labelText: 'Minutes available per week (optional)'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: NorevyaSpacing.md),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(_targetDate == null ? 'Target date (optional)' : 'Target: ${_targetDate!.toLocal()}'.split(' ').first),
              trailing: const Icon(Icons.calendar_today_outlined),
              onTap: _pickTargetDate,
            ),
            const SizedBox(height: NorevyaSpacing.md),
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(labelText: 'Notes'),
              maxLines: 3,
            ),
            const SizedBox(height: NorevyaSpacing.md),
            Text(
              'Norevya will start you off with six standard stages — Orientation, Foundations, '
              'Core concepts, Practice, Deeper study, and Review or project. You can add, remove, '
              'or check off any of them from the goal\'s details screen.',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: NorevyaSpacing.lg),
            if (state.hasError)
              Padding(
                padding: const EdgeInsets.only(bottom: NorevyaSpacing.md),
                child: Text('Could not save this goal: ${state.error}', style: TextStyle(color: theme.colorScheme.error)),
              ),
            PrimaryActionButton(
              label: state.isLoading ? 'Saving...' : 'Start this goal',
              onPressed: state.isLoading ? null : _submit,
            ),
            const SizedBox(height: NorevyaSpacing.xxl),
          ],
        ),
      ),
    );
  }
}
