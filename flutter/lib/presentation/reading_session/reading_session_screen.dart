import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:norevya/domain/entities/mood.dart';
import 'package:norevya/presentation/common_widgets/empty_state.dart';
import 'package:norevya/presentation/common_widgets/mood_selector.dart';
import 'package:norevya/presentation/common_widgets/norevya_app_bar.dart';
import 'package:norevya/presentation/common_widgets/norevya_scaffold.dart';
import 'package:norevya/presentation/common_widgets/primary_action_button.dart';
import 'package:norevya/presentation/reading_session/controllers/reading_session_controller.dart';
import 'package:norevya/presentation/reading_session/widgets/finish_session_sheet.dart';
import 'package:norevya/providers/repository_providers.dart';
import 'package:norevya/theme/radius.dart';
import 'package:norevya/theme/spacing.dart';

/// A live reading session: the timer starts as soon as this screen opens
/// (or resumes an already-active session for this book). Leaving without
/// tapping "Finish" is fine — the session just stays open, resumable later.
/// No blocking confirmation on exit; that would contradict the app's
/// low-pressure principle.
class ReadingSessionScreen extends ConsumerStatefulWidget {
  const ReadingSessionScreen({super.key, required this.bookId});
  final String bookId;

  @override
  ConsumerState<ReadingSessionScreen> createState() => _ReadingSessionScreenState();
}

class _ReadingSessionScreenState extends ConsumerState<ReadingSessionScreen> {
  String? _sessionId;
  DateTime? _startTime;
  Timer? _ticker;
  Duration _elapsed = Duration.zero;
  ReadingMood? _moodBefore;
  bool _initializing = true;
  bool _failed = false;
  bool _finishing = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final session = await ref.read(readingSessionControllerProvider.notifier).startOrResume(widget.bookId);
    if (!mounted) return;
    if (session == null) {
      setState(() {
        _initializing = false;
        _failed = true;
      });
      return;
    }
    _sessionId = session.id;
    _startTime = session.startTime;
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _startTime != null) {
        setState(() => _elapsed = DateTime.now().difference(_startTime!));
      }
    });
    setState(() {
      _elapsed = DateTime.now().difference(_startTime!);
      _initializing = false;
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  String _formatElapsed(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final hours = d.inHours;
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return hours > 0 ? '$hours:$minutes:$seconds' : '$minutes:$seconds';
  }

  Future<void> _finish() async {
    final result = await FinishSessionSheet.show(context);
    if (result == null || _sessionId == null) return;
    setState(() => _finishing = true);
    final success = await ref.read(readingSessionControllerProvider.notifier).finish(
          sessionId: _sessionId!,
          moodBefore: _moodBefore,
          moodAfter: result.moodAfter,
          pagesRead: result.pagesRead,
          note: result.note,
          focusLevel: result.focusLevel,
        );
    if (!mounted) return;
    if (success) {
      context.pop();
    } else {
      setState(() => _finishing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookAsync = ref.watch(bookByIdStreamProvider(widget.bookId));
    final theme = Theme.of(context);

    return NorevyaScaffold(
      appBar: const NorevyaAppBar(title: 'Reading session', showAiAction: false, showSettingsAction: false),
      body: _initializing
          ? const Center(child: CircularProgressIndicator())
          : _failed
              ? const EmptyState(
                  icon: Icons.error_outline,
                  title: 'Could not start this session',
                  message: 'Try again from the book\'s details screen.',
                )
              : bookAsync.when(
                  data: (book) {
                    if (book == null) {
                      return const EmptyState(
                        icon: Icons.menu_book_outlined,
                        title: 'Not found',
                        message: 'This book may have been deleted.',
                      );
                    }
                    return Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(vertical: NorevyaSpacing.xl),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ClipRRect(
                              borderRadius: NorevyaRadius.lgRadius,
                              child: book.coverPath != null
                                  ? Image.file(File(book.coverPath!), width: 120, height: 160, fit: BoxFit.cover)
                                  : Container(
                                      width: 120,
                                      height: 160,
                                      color: theme.colorScheme.surfaceContainerHigh,
                                      child: Icon(Icons.menu_book_outlined, size: 40, color: theme.colorScheme.onSurfaceVariant),
                                    ),
                            ),
                            const SizedBox(height: NorevyaSpacing.lg),
                            Text(book.title, style: theme.textTheme.headlineSmall, textAlign: TextAlign.center),
                            if (book.authors.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: NorevyaSpacing.xs),
                                child: Text(
                                  book.authors.join(', '),
                                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                                ),
                              ),
                            const SizedBox(height: NorevyaSpacing.xxl),
                            Text(_formatElapsed(_elapsed), style: theme.textTheme.displayMedium),
                            const SizedBox(height: NorevyaSpacing.xxl),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: NorevyaSpacing.lg),
                              child: MoodSelector(
                                label: 'How do you feel right now?',
                                selected: _moodBefore,
                                onChanged: (m) => setState(() => _moodBefore = m),
                              ),
                            ),
                            const SizedBox(height: NorevyaSpacing.xxl),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: NorevyaSpacing.lg),
                              child: PrimaryActionButton(
                                label: _finishing ? 'Saving...' : 'Finish session',
                                icon: Icons.check_circle_outline,
                                onPressed: _finishing ? null : _finish,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (error, stackTrace) => Center(child: Text('Could not load this book: $error')),
                ),
    );
  }
}
