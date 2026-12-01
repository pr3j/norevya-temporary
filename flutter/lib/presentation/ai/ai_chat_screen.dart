import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:norevya/domain/entities/ai_settings.dart';
import 'package:norevya/presentation/ai/controllers/ai_chat_context_controller.dart';
import 'package:norevya/presentation/ai/controllers/ai_chat_controller.dart';
import 'package:norevya/presentation/ai/widgets/ai_context_picker_dialog.dart';
import 'package:norevya/presentation/ai/widgets/ai_message_bubble.dart';
import 'package:norevya/presentation/common_widgets/empty_state.dart';
import 'package:norevya/presentation/common_widgets/norevya_app_bar.dart';
import 'package:norevya/presentation/common_widgets/norevya_scaffold.dart';
import 'package:norevya/presentation/common_widgets/offline_banner.dart';
import 'package:norevya/providers/repository_providers.dart';
import 'package:norevya/providers/service_providers.dart';
import 'package:norevya/routing/route_paths.dart';
import 'package:norevya/theme/app_display_preferences_provider.dart';
import 'package:norevya/theme/spacing.dart';

class AiChatScreen extends ConsumerStatefulWidget {
  const AiChatScreen({super.key});

  @override
  ConsumerState<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends ConsumerState<AiChatScreen> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _addContext() async {
    final selection = ref.read(aiChatContextControllerProvider);
    final result = await AiContextPickerDialog.show(context, initialBooks: selection.books, initialGoal: selection.goal);
    if (result != null) {
      ref.read(aiChatContextControllerProvider.notifier).setSelection(books: result.books, goal: result.goal);
    }
  }

  Future<bool> _confirmSend(AiChatContextSelection selection, AiSettings settings) async {
    final lines = <String>[
      if (selection.books.isNotEmpty) '${selection.books.length} book(s): ${selection.books.map((b) => b.title).join(', ')}',
      if (selection.goal != null) 'Learning goal: ${selection.goal!.title}',
      if (selection.books.isNotEmpty && !settings.sendBookMetadata) 'Book details excluded (off in Settings)',
      if (selection.books.isNotEmpty && !settings.sendNotes) 'Notes excluded (off in Settings)',
      if (selection.books.isNotEmpty && !settings.sendReadingHistory) 'Reading history excluded (off in Settings)',
      if (selection.goal != null && !settings.sendLearningGoals) 'Learning goal details excluded (off in Settings)',
    ];
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Send this message?'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (lines.isEmpty)
                const Text('No extra context — just your message.')
              else
                for (final line in lines) Padding(padding: const EdgeInsets.only(bottom: 4), child: Text('• $line')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Send')),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _send() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    final selection = ref.read(aiChatContextControllerProvider);
    final settings = await ref.read(aiSettingsStreamProvider.future);
    final hasContext = selection.books.isNotEmpty || selection.goal != null;

    if (hasContext || settings.askBeforeEveryRequest) {
      final confirmed = await _confirmSend(selection, settings);
      if (!confirmed) return;
    }

    _textController.clear();
    await ref.read(aiChatControllerProvider.notifier).sendMessage(
          text: text,
          selectedBooks: selection.books,
          selectedGoal: selection.goal,
        );
    ref.read(aiChatContextControllerProvider.notifier).clear();

    if (mounted && _scrollController.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_scrollController.hasClients) return;
        final reduceMotion = ref.read(appDisplayPreferencesControllerProvider).reduceMotion;
        if (reduceMotion) {
          _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
        } else {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasKeyAsync = ref.watch(hasStoredApiKeyProvider);
    final isOnlineAsync = ref.watch(isOnlineProvider);
    final isOffline = isOnlineAsync.valueOrNull == false;

    return NorevyaScaffold(
      appBar: const NorevyaAppBar(title: 'AI Chat', showAiAction: false),
      padBody: false,
      body: Column(
        children: [
          if (isOffline) const OfflineBanner(),
          Expanded(
            child: hasKeyAsync.when(
              data: (hasKey) {
                if (!hasKey) {
                  return EmptyState(
                    icon: Icons.forum_outlined,
                    title: 'No AI provider configured',
                    message: 'Add your own API key in AI Settings to use this optional workspace. '
                        'Nothing here is required for the rest of Norevya.',
                    actionLabel: 'Open AI Settings',
                    onAction: () => context.push(RoutePaths.aiSettings),
                  );
                }
                return _buildChat(context);
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => Center(child: Text('Could not check AI settings: $error')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChat(BuildContext context) {
    final conversationIdAsync = ref.watch(currentAiConversationIdProvider);
    final selection = ref.watch(aiChatContextControllerProvider);
    final sendState = ref.watch(aiChatControllerProvider);

    return conversationIdAsync.when(
      data: (conversationId) {
        final messagesAsync = ref.watch(aiMessagesStreamProvider(conversationId));
        return Column(
          children: [
            Expanded(
              child: messagesAsync.when(
                data: (messages) {
                  if (messages.isEmpty) {
                    return const EmptyState(
                      icon: Icons.auto_awesome_outlined,
                      title: 'Ask about your books or a learning goal',
                      message: 'Discuss a book, get reflection questions, or find prerequisites for something '
                          "you're learning. Nothing is shared unless you add it below.",
                    );
                  }
                  return ListView.separated(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: NorevyaSpacing.lg, vertical: NorevyaSpacing.md),
                    itemCount: messages.length,
                    separatorBuilder: (context, index) => const SizedBox(height: NorevyaSpacing.sm),
                    itemBuilder: (context, index) => AiMessageBubble(message: messages[index]),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stackTrace) => Center(child: Text('Could not load messages: $error')),
              ),
            ),
            if (sendState.hasError)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: NorevyaSpacing.lg),
                child: Text(
                  'That message could not be sent: ${sendState.error}',
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            if (selection.books.isNotEmpty || selection.goal != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: NorevyaSpacing.lg, vertical: NorevyaSpacing.xs),
                child: Wrap(
                  spacing: NorevyaSpacing.sm,
                  children: [
                    for (final book in selection.books)
                      Chip(
                        label: Text(book.title),
                        onDeleted: () => ref.read(aiChatContextControllerProvider.notifier).toggleBook(book),
                      ),
                    if (selection.goal != null)
                      Chip(
                        label: Text(selection.goal!.title),
                        onDeleted: () => ref.read(aiChatContextControllerProvider.notifier).setGoal(null),
                      ),
                  ],
                ),
              ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  NorevyaSpacing.lg,
                  NorevyaSpacing.sm,
                  NorevyaSpacing.lg,
                  NorevyaSpacing.md,
                ),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Add context',
                      icon: const Icon(Icons.attach_file),
                      onPressed: _addContext,
                    ),
                    Expanded(
                      child: TextField(
                        controller: _textController,
                        decoration: const InputDecoration(hintText: 'Ask something...'),
                        minLines: 1,
                        maxLines: 4,
                        onSubmitted: (_) => _send(),
                      ),
                    ),
                    const SizedBox(width: NorevyaSpacing.xs),
                    IconButton.filled(
                      tooltip: 'Send',
                      onPressed: sendState.isLoading ? null : _send,
                      icon: sendState.isLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.send),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => Center(child: Text('Could not start a conversation: $error')),
    );
  }
}
