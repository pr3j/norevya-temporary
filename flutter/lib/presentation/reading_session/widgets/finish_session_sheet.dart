import 'package:flutter/material.dart';
import 'package:norevya/domain/entities/mood.dart';
import 'package:norevya/presentation/common_widgets/mood_selector.dart';
import 'package:norevya/presentation/common_widgets/primary_action_button.dart';
import 'package:norevya/theme/spacing.dart';

class FinishSessionResult {
  const FinishSessionResult({this.pagesRead, this.moodAfter, this.note, required this.focusLevel});
  final int? pagesRead;
  final ReadingMood? moodAfter;
  final String? note;
  final int focusLevel;
}

class FinishSessionSheet extends StatefulWidget {
  const FinishSessionSheet({super.key});

  static Future<FinishSessionResult?> show(BuildContext context) {
    return showModalBottomSheet<FinishSessionResult>(
      context: context,
      isScrollControlled: true,
      builder: (context) => const Padding(
        padding: EdgeInsets.only(bottom: 24),
        child: FinishSessionSheet(),
      ),
    );
  }

  @override
  State<FinishSessionSheet> createState() => _FinishSessionSheetState();
}

class _FinishSessionSheetState extends State<FinishSessionSheet> {
  final _pagesController = TextEditingController();
  final _noteController = TextEditingController();
  ReadingMood? _moodAfter;
  double _focusLevel = 3;

  @override
  void dispose() {
    _pagesController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: NorevyaSpacing.lg,
        right: NorevyaSpacing.lg,
        top: NorevyaSpacing.lg,
        bottom: MediaQuery.of(context).viewInsets.bottom + NorevyaSpacing.lg,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Wrap up this session', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: NorevyaSpacing.lg),
            TextField(
              controller: _pagesController,
              decoration: const InputDecoration(labelText: 'Pages read (optional)'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: NorevyaSpacing.lg),
            MoodSelector(label: 'How do you feel now?', selected: _moodAfter, onChanged: (m) => setState(() => _moodAfter = m)),
            const SizedBox(height: NorevyaSpacing.lg),
            Text('Focus level: ${_focusLevel.round()}/5'),
            Slider(
              value: _focusLevel,
              min: 1,
              max: 5,
              divisions: 4,
              label: _focusLevel.round().toString(),
              onChanged: (value) => setState(() => _focusLevel = value),
            ),
            const SizedBox(height: NorevyaSpacing.md),
            TextField(
              controller: _noteController,
              decoration: const InputDecoration(hintText: 'Anything to note? (optional)'),
              maxLines: 3,
            ),
            const SizedBox(height: NorevyaSpacing.lg),
            PrimaryActionButton(
              label: 'Finish session',
              onPressed: () => Navigator.of(context).pop(
                FinishSessionResult(
                  pagesRead: int.tryParse(_pagesController.text.trim()),
                  moodAfter: _moodAfter,
                  note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
                  focusLevel: _focusLevel.round(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
