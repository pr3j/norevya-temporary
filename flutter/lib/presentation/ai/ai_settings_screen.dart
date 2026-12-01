import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:norevya/presentation/ai/controllers/ai_settings_controller.dart';
import 'package:norevya/presentation/common_widgets/confirm_delete_dialog.dart';
import 'package:norevya/presentation/common_widgets/norevya_app_bar.dart';
import 'package:norevya/presentation/common_widgets/norevya_scaffold.dart';
import 'package:norevya/presentation/common_widgets/primary_action_button.dart';
import 'package:norevya/presentation/common_widgets/section_header.dart';
import 'package:norevya/providers/repository_providers.dart';
import 'package:norevya/theme/spacing.dart';

class AiSettingsScreen extends ConsumerStatefulWidget {
  const AiSettingsScreen({super.key});

  @override
  ConsumerState<AiSettingsScreen> createState() => _AiSettingsScreenState();
}

class _AiSettingsScreenState extends ConsumerState<AiSettingsScreen> {
  final _apiKeyController = TextEditingController();
  final _modelController = TextEditingController();
  final _baseUrlController = TextEditingController();
  final _maxTokensController = TextEditingController();
  final _timeoutController = TextEditingController();
  bool _obscureKey = true;
  bool _editingKey = false;
  bool _loadedFromSettings = false;
  double _temperature = 0.7;

  @override
  void dispose() {
    _apiKeyController.dispose();
    _modelController.dispose();
    _baseUrlController.dispose();
    _maxTokensController.dispose();
    _timeoutController.dispose();
    super.dispose();
  }

  Future<void> _saveKey() async {
    final key = _apiKeyController.text.trim();
    if (key.isEmpty) return;
    final success = await ref.read(aiSettingsControllerProvider.notifier).saveApiKey(key);
    if (!mounted) return;
    if (success) {
      _apiKeyController.clear();
      setState(() => _editingKey = false);
      ref.invalidate(hasStoredApiKeyProvider);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('API key saved securely.')));
    }
  }

  Future<void> _deleteKey() async {
    final confirmed = await ConfirmDeleteDialog.show(context, itemName: 'your stored API key');
    if (!confirmed) return;
    final success = await ref.read(aiSettingsControllerProvider.notifier).deleteApiKey();
    if (!mounted) return;
    if (success) {
      ref.invalidate(hasStoredApiKeyProvider);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('API key deleted.')));
    }
  }

  Future<void> _testConnection() async {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Testing connection...')));
    final ok = await ref.read(aiSettingsControllerProvider.notifier).testConnection();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? 'Connected successfully.' : 'Could not connect — check your key, model, and URL.')),
    );
  }

  Future<void> _clearHistory() async {
    final confirmed = await ConfirmDeleteDialog.show(context, itemName: 'your AI chat history');
    if (!confirmed) return;
    await ref.read(aiSettingsControllerProvider.notifier).clearChatHistory();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Chat history cleared.')));
  }

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(aiSettingsStreamProvider);
    final hasKeyAsync = ref.watch(hasStoredApiKeyProvider);
    final controllerState = ref.watch(aiSettingsControllerProvider);
    final theme = Theme.of(context);

    return NorevyaScaffold(
      appBar: const NorevyaAppBar(title: 'AI Settings', showAiAction: false),
      body: settingsAsync.when(
        data: (settings) {
          if (!_loadedFromSettings) {
            _modelController.text = settings.model;
            _baseUrlController.text = settings.baseUrl ?? '';
            _maxTokensController.text = settings.maxTokens.toString();
            _timeoutController.text = settings.timeoutSeconds.toString();
            _temperature = settings.temperature;
            _loadedFromSettings = true;
          }

          void persist({
            String? model,
            String? baseUrl,
            double? temperature,
            int? maxTokens,
            int? timeoutSeconds,
            bool? sendBookMetadata,
            bool? sendNotes,
            bool? sendReadingHistory,
            bool? sendLearningGoals,
            bool? askBeforeEveryRequest,
          }) {
            ref.read(aiSettingsControllerProvider.notifier).updateSettings(
                  settings.copyWith(
                    model: model ?? settings.model,
                    baseUrl: baseUrl ?? settings.baseUrl,
                    temperature: temperature ?? settings.temperature,
                    maxTokens: maxTokens ?? settings.maxTokens,
                    timeoutSeconds: timeoutSeconds ?? settings.timeoutSeconds,
                    sendBookMetadata: sendBookMetadata ?? settings.sendBookMetadata,
                    sendNotes: sendNotes ?? settings.sendNotes,
                    sendReadingHistory: sendReadingHistory ?? settings.sendReadingHistory,
                    sendLearningGoals: sendLearningGoals ?? settings.sendLearningGoals,
                    askBeforeEveryRequest: askBeforeEveryRequest ?? settings.askBeforeEveryRequest,
                  ),
                );
          }

          return ListView(
            children: [
              const SizedBox(height: NorevyaSpacing.md),
              Container(
                padding: const EdgeInsets.all(NorevyaSpacing.md),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  "Norevya's core features never require AI and never send your data anywhere. "
                  'This workspace is entirely optional. When you use it, messages go directly from '
                  'this device to the provider below, using your own key. Nothing is sent '
                  "automatically — you choose what context to attach to each message and review "
                  "exactly what will be shared before it's sent. Your key is stored in this device's "
                  'secure credential storage, never in the app database, and never logged.',
                  style: theme.textTheme.bodySmall,
                ),
              ),
              const SectionHeader(title: 'Provider'),
              const ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('OpenAI-compatible'),
                subtitle: Text('Works with OpenAI or any compatible self-hosted/gateway endpoint'),
              ),
              const SectionHeader(title: 'API key'),
              hasKeyAsync.when(
                data: (hasKey) {
                  if (hasKey && !_editingKey) {
                    return Row(
                      children: [
                        const Icon(Icons.check_circle_outline, color: Colors.green),
                        const SizedBox(width: NorevyaSpacing.sm),
                        const Expanded(child: Text('A key is stored securely on this device.')),
                        TextButton(onPressed: () => setState(() => _editingKey = true), child: const Text('Replace')),
                        TextButton(onPressed: _deleteKey, child: const Text('Delete')),
                      ],
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _apiKeyController,
                        obscureText: _obscureKey,
                        decoration: InputDecoration(
                          labelText: 'API key',
                          suffixIcon: IconButton(
                            tooltip: _obscureKey ? 'Show key' : 'Hide key',
                            icon: Icon(_obscureKey ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                            onPressed: () => setState(() => _obscureKey = !_obscureKey),
                          ),
                        ),
                      ),
                      const SizedBox(height: NorevyaSpacing.sm),
                      PrimaryActionButton(label: 'Save key', onPressed: _saveKey),
                    ],
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, st) => Text('Could not check key status: $e'),
              ),
              const SectionHeader(title: 'Model & connection'),
              TextField(
                controller: _modelController,
                decoration: const InputDecoration(labelText: 'Model'),
                onEditingComplete: () => persist(model: _modelController.text.trim()),
                onTapOutside: (_) => persist(model: _modelController.text.trim()),
              ),
              const SizedBox(height: NorevyaSpacing.md),
              TextField(
                controller: _baseUrlController,
                decoration: const InputDecoration(labelText: 'Base URL (optional)', hintText: 'Leave blank for api.openai.com'),
                keyboardType: TextInputType.url,
                onEditingComplete: () => persist(baseUrl: _baseUrlController.text.trim().isEmpty ? null : _baseUrlController.text.trim()),
                onTapOutside: (_) => persist(baseUrl: _baseUrlController.text.trim().isEmpty ? null : _baseUrlController.text.trim()),
              ),
              const SizedBox(height: NorevyaSpacing.md),
              Text('Creativity (temperature): ${_temperature.toStringAsFixed(1)}'),
              Slider(
                value: _temperature,
                min: 0,
                max: 2,
                divisions: 20,
                label: _temperature.toStringAsFixed(1),
                onChanged: (v) => setState(() => _temperature = v),
                onChangeEnd: (v) => persist(temperature: v),
              ),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _maxTokensController,
                      decoration: const InputDecoration(labelText: 'Max output tokens'),
                      keyboardType: TextInputType.number,
                      onEditingComplete: () => persist(maxTokens: int.tryParse(_maxTokensController.text.trim())),
                      onTapOutside: (_) => persist(maxTokens: int.tryParse(_maxTokensController.text.trim())),
                    ),
                  ),
                  const SizedBox(width: NorevyaSpacing.md),
                  Expanded(
                    child: TextField(
                      controller: _timeoutController,
                      decoration: const InputDecoration(labelText: 'Timeout (seconds)'),
                      keyboardType: TextInputType.number,
                      onEditingComplete: () => persist(timeoutSeconds: int.tryParse(_timeoutController.text.trim())),
                      onTapOutside: (_) => persist(timeoutSeconds: int.tryParse(_timeoutController.text.trim())),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: NorevyaSpacing.sm),
              OutlinedButton.icon(
                onPressed: controllerState.isLoading ? null : _testConnection,
                icon: const Icon(Icons.wifi_tethering),
                label: const Text('Test connection'),
              ),
              const SectionHeader(title: 'What can be shared'),
              Text(
                'All off by default. Turning one on only allows that category to be attached — '
                "you still choose which specific books or goal to include on each message.",
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Book metadata'),
                subtitle: const Text('Title, authors, description'),
                value: settings.sendBookMetadata,
                onChanged: (v) => persist(sendBookMetadata: v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Notes'),
                subtitle: const Text('Your personal notes on a book'),
                value: settings.sendNotes,
                onChanged: (v) => persist(sendNotes: v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Reading history'),
                subtitle: const Text('Session counts and dates for a book'),
                value: settings.sendReadingHistory,
                onChanged: (v) => persist(sendReadingHistory: v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Learning goals'),
                subtitle: const Text('Goal title and description'),
                value: settings.sendLearningGoals,
                onChanged: (v) => persist(sendLearningGoals: v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Ask before every request'),
                subtitle: const Text('Confirm even messages with no context attached'),
                value: settings.askBeforeEveryRequest,
                onChanged: (v) => persist(askBeforeEveryRequest: v),
              ),
              const SectionHeader(title: 'Usage'),
              Text('${settings.requestCount} request${settings.requestCount == 1 ? '' : 's'} sent from this device.'),
              const SizedBox(height: NorevyaSpacing.sm),
              OutlinedButton.icon(
                onPressed: _clearHistory,
                icon: const Icon(Icons.delete_sweep_outlined),
                label: const Text('Clear chat history'),
              ),
              const SizedBox(height: NorevyaSpacing.xxl),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(child: Text('Could not load AI settings: $error')),
      ),
    );
  }
}
