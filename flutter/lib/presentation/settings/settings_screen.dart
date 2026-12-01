import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:norevya/domain/entities/book.dart';
import 'package:norevya/domain/entities/mood.dart';
import 'package:norevya/presentation/common_widgets/confirm_delete_dialog.dart';
import 'package:norevya/presentation/common_widgets/norevya_app_bar.dart';
import 'package:norevya/presentation/common_widgets/norevya_scaffold.dart';
import 'package:norevya/presentation/common_widgets/section_header.dart';
import 'package:norevya/presentation/settings/controllers/export_import_controller.dart';
import 'package:norevya/presentation/settings/controllers/notification_preferences_provider.dart';
import 'package:norevya/presentation/settings/controllers/user_preferences_controller.dart';
import 'package:norevya/providers/repository_providers.dart';
import 'package:norevya/providers/service_providers.dart';
import 'package:norevya/routing/route_paths.dart';
import 'package:norevya/theme/app_display_preferences_provider.dart';
import 'package:norevya/theme/spacing.dart';
import 'package:norevya/theme/theme_mode_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _displayNameController = TextEditingController();
  final _preferredLanguageController = TextEditingController();
  final _readingLanguagesController = TextEditingController();
  final _preferredGenresController = TextEditingController();
  final _typicalSessionController = TextEditingController();
  bool _loadedPrefs = false;
  Set<String> _selectedFormats = {};
  Set<String> _selectedMoods = {};
  String _difficultyPreference = 'any';
  double _diversity = 0.4;

  @override
  void dispose() {
    _displayNameController.dispose();
    _preferredLanguageController.dispose();
    _readingLanguagesController.dispose();
    _preferredGenresController.dispose();
    _typicalSessionController.dispose();
    super.dispose();
  }

  Future<void> _exportData() async {
    final path = await ref.read(exportImportControllerProvider.notifier).exportAndGetPath();
    if (!mounted) return;
    if (path == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not export your data.')));
      return;
    }
    await SharePlus.instance.share(ShareParams(files: [XFile(path)], subject: 'Norevya export'));
  }

  Future<void> _importData() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['json']);
    final path = result?.files.single.path;
    if (path == null) return;
    final content = await File(path).readAsString();
    final summary = await ref.read(exportImportControllerProvider.notifier).importJson(content);
    if (!mounted) return;
    if (summary == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not import that file — it may not be a valid Norevya export.")),
      );
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Import complete'),
        content: Text(
          'Added ${summary.booksAdded} book(s), ${summary.collectionsAdded} collection(s), '
          '${summary.tagsAdded} tag(s), ${summary.journalEntriesAdded} journal entr(y/ies), '
          '${summary.learningGoalsAdded} learning goal(s), and ${summary.resourcesAdded} resource(s). '
          "Nothing already in your library was changed or removed.",
        ),
        actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('OK'))],
      ),
    );
  }

  Future<void> _clearAllData() async {
    final confirmed = await ConfirmDeleteDialog.show(
      context,
      itemName: 'ALL your local data — every book, note, session, and setting',
    );
    if (!confirmed) return;
    final success = await ref.read(exportImportControllerProvider.notifier).clearAllData();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(success ? 'All local data cleared.' : 'Could not clear local data.')),
    );
  }

  Future<void> _pickQuietHours(bool isStart) async {
    final notif = ref.read(notificationPreferencesControllerProvider);
    final current = isStart ? notif.quietHoursStart : notif.quietHoursEnd;
    final parts = current.split(':');
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1])),
    );
    if (picked == null) return;
    final formatted = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    final controller = ref.read(notificationPreferencesControllerProvider.notifier);
    if (isStart) {
      controller.setQuietHours(formatted, notif.quietHoursEnd);
    } else {
      controller.setQuietHours(notif.quietHoursStart, formatted);
    }
  }

  void _showPlaceholderDoc(String title, String body) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(child: Text(body)),
        actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Close'))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prefsAsync = ref.watch(userPreferencesStreamProvider);
    final themeMode = ref.watch(themeModeControllerProvider);
    final display = ref.watch(appDisplayPreferencesControllerProvider);
    final notif = ref.watch(notificationPreferencesControllerProvider);
    final packageInfoAsync = ref.watch(packageInfoProvider);
    final theme = Theme.of(context);

    return NorevyaScaffold(
      appBar: const NorevyaAppBar(title: 'Settings', showSettingsAction: false),
      body: prefsAsync.when(
        data: (prefs) {
          if (!_loadedPrefs) {
            _displayNameController.text = prefs.displayName ?? '';
            _preferredLanguageController.text = prefs.preferredLanguage;
            _readingLanguagesController.text = prefs.readingLanguages.join(', ');
            _preferredGenresController.text = prefs.preferredGenres.join(', ');
            _typicalSessionController.text = prefs.typicalSessionMinutes.toString();
            _selectedFormats = prefs.preferredFormats.toSet();
            _selectedMoods = prefs.moodPreferences.toSet();
            _difficultyPreference = prefs.difficultyPreference;
            _diversity = prefs.recommendationDiversity;
            _loadedPrefs = true;
          }

          void persist() {
            List<String> splitCsv(String v) => v.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
            ref.read(userPreferencesControllerProvider.notifier).update(
                  prefs.copyWith(
                    displayName: _displayNameController.text.trim().isEmpty ? null : _displayNameController.text.trim(),
                    preferredLanguage: _preferredLanguageController.text.trim().isEmpty
                        ? prefs.preferredLanguage
                        : _preferredLanguageController.text.trim(),
                    readingLanguages: splitCsv(_readingLanguagesController.text),
                    preferredGenres: splitCsv(_preferredGenresController.text),
                    preferredFormats: _selectedFormats.toList(),
                    moodPreferences: _selectedMoods.toList(),
                    typicalSessionMinutes: int.tryParse(_typicalSessionController.text.trim()) ?? prefs.typicalSessionMinutes,
                    difficultyPreference: _difficultyPreference,
                    recommendationDiversity: _diversity,
                  ),
                );
          }

          return ListView(
            children: [
              const SectionHeader(title: 'Profile'),
              TextField(
                controller: _displayNameController,
                decoration: const InputDecoration(labelText: 'Display name (optional)'),
                onEditingComplete: persist,
                onTapOutside: (_) => persist(),
              ),
              const SizedBox(height: NorevyaSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _preferredLanguageController,
                      decoration: const InputDecoration(labelText: 'Preferred language'),
                      onEditingComplete: persist,
                      onTapOutside: (_) => persist(),
                    ),
                  ),
                  const SizedBox(width: NorevyaSpacing.md),
                  Expanded(
                    child: TextField(
                      controller: _readingLanguagesController,
                      decoration: const InputDecoration(labelText: 'Reading languages'),
                      onEditingComplete: persist,
                      onTapOutside: (_) => persist(),
                    ),
                  ),
                ],
              ),
              const SectionHeader(title: 'Reading preferences'),
              TextField(
                controller: _preferredGenresController,
                decoration: const InputDecoration(labelText: 'Preferred genres (comma separated)'),
                onEditingComplete: persist,
                onTapOutside: (_) => persist(),
              ),
              const SizedBox(height: NorevyaSpacing.md),
              Text('Preferred formats', style: theme.textTheme.labelLarge),
              Wrap(
                spacing: NorevyaSpacing.sm,
                runSpacing: NorevyaSpacing.sm,
                children: [
                  for (final format in BookFormat.values)
                    FilterChip(
                      label: Text(format.label),
                      selected: _selectedFormats.contains(format.name),
                      onSelected: (v) => setState(() {
                        if (v) {
                          _selectedFormats.add(format.name);
                        } else {
                          _selectedFormats.remove(format.name);
                        }
                        persist();
                      }),
                    ),
                ],
              ),
              const SizedBox(height: NorevyaSpacing.md),
              Text('Mood preferences', style: theme.textTheme.labelLarge),
              Wrap(
                spacing: NorevyaSpacing.sm,
                runSpacing: NorevyaSpacing.sm,
                children: [
                  for (final mood in ReadingMood.values)
                    FilterChip(
                      label: Text(mood.label),
                      selected: _selectedMoods.contains(mood.name),
                      onSelected: (v) => setState(() {
                        if (v) {
                          _selectedMoods.add(mood.name);
                        } else {
                          _selectedMoods.remove(mood.name);
                        }
                        persist();
                      }),
                    ),
                ],
              ),
              const SizedBox(height: NorevyaSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _typicalSessionController,
                      decoration: const InputDecoration(labelText: 'Typical session (minutes)'),
                      keyboardType: TextInputType.number,
                      onEditingComplete: persist,
                      onTapOutside: (_) => persist(),
                    ),
                  ),
                  const SizedBox(width: NorevyaSpacing.md),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _difficultyPreference,
                      decoration: const InputDecoration(labelText: 'Difficulty'),
                      items: const [
                        DropdownMenuItem(value: 'any', child: Text('Any')),
                        DropdownMenuItem(value: 'easy', child: Text('Easy')),
                        DropdownMenuItem(value: 'moderate', child: Text('Moderate')),
                        DropdownMenuItem(value: 'challenging', child: Text('Challenging')),
                      ],
                      onChanged: (v) => setState(() {
                        _difficultyPreference = v ?? 'any';
                        persist();
                      }),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: NorevyaSpacing.md),
              Text('Recommendation diversity: ${(_diversity * 100).round()}%'),
              Slider(
                value: _diversity,
                onChanged: (v) => setState(() => _diversity = v),
                onChangeEnd: (v) => persist(),
              ),
              const SectionHeader(title: 'Appearance'),
              SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(value: ThemeMode.light, label: Text('Light'), icon: Icon(Icons.light_mode_outlined)),
                  ButtonSegment(value: ThemeMode.system, label: Text('System'), icon: Icon(Icons.brightness_auto_outlined)),
                  ButtonSegment(value: ThemeMode.dark, label: Text('Dark'), icon: Icon(Icons.dark_mode_outlined)),
                ],
                selected: {themeMode},
                onSelectionChanged: (s) => ref.read(themeModeControllerProvider.notifier).setThemeMode(s.first),
              ),
              const SizedBox(height: NorevyaSpacing.md),
              Text('Accent color', style: theme.textTheme.labelLarge),
              const SizedBox(height: NorevyaSpacing.sm),
              Row(
                children: [
                  for (final accent in AppAccentColor.values)
                    Padding(
                      padding: const EdgeInsets.only(right: NorevyaSpacing.md),
                      child: Semantics(
                        button: true,
                        label: '${accent.label} accent${display.accentColor == accent ? ', selected' : ''}',
                        child: GestureDetector(
                          onTap: () => ref.read(appDisplayPreferencesControllerProvider.notifier).setAccentColor(accent),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: accent.swatch(theme.brightness),
                              shape: BoxShape.circle,
                              border: display.accentColor == accent
                                  ? Border.all(color: theme.colorScheme.onSurface, width: 3)
                                  : null,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: NorevyaSpacing.md),
              SegmentedButton<AppDensityPreference>(
                segments: [
                  for (final d in AppDensityPreference.values) ButtonSegment(value: d, label: Text(d.label)),
                ],
                selected: {display.density},
                onSelectionChanged: (s) =>
                    ref.read(appDisplayPreferencesControllerProvider.notifier).setDensity(s.first),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Reduce motion'),
                value: display.reduceMotion,
                onChanged: (v) => ref.read(appDisplayPreferencesControllerProvider.notifier).setReduceMotion(v),
              ),
              const SectionHeader(title: 'Privacy & data'),
              Text(
                "Norevya is local-first: your library, journal, and learning goals live only on this device "
                'unless you export them yourself. The optional AI workspace is the only feature that sends '
                'anything off-device, and only when you explicitly use it.',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: NorevyaSpacing.sm),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.smart_toy_outlined),
                title: const Text('AI & privacy controls'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(RoutePaths.aiSettings),
              ),
              const SizedBox(height: NorevyaSpacing.sm),
              OutlinedButton.icon(
                onPressed: _exportData,
                icon: const Icon(Icons.upload_outlined),
                label: const Text('Export data'),
              ),
              const SizedBox(height: NorevyaSpacing.sm),
              OutlinedButton.icon(
                onPressed: _importData,
                icon: const Icon(Icons.download_outlined),
                label: const Text('Import data'),
              ),
              const SizedBox(height: NorevyaSpacing.sm),
              Text(
                'Importing only adds items — it never overwrites or deletes anything already in your library.',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: NorevyaSpacing.md),
              OutlinedButton.icon(
                onPressed: _clearAllData,
                style: OutlinedButton.styleFrom(foregroundColor: theme.colorScheme.error),
                icon: const Icon(Icons.delete_forever_outlined),
                label: const Text('Clear all local data'),
              ),
              const SectionHeader(title: 'Notifications'),
              const Text('Off by default. Norevya avoids constant nudges — these are here for when you want them.'),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Reading reminders'),
                value: notif.readingRemindersEnabled,
                onChanged: (v) => ref.read(notificationPreferencesControllerProvider.notifier).setReadingReminders(v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Learning reminders'),
                value: notif.learningRemindersEnabled,
                onChanged: (v) => ref.read(notificationPreferencesControllerProvider.notifier).setLearningReminders(v),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Quiet hours'),
                subtitle: Text('${notif.quietHoursStart} – ${notif.quietHoursEnd}'),
                trailing: Wrap(
                  spacing: NorevyaSpacing.sm,
                  children: [
                    TextButton(onPressed: () => _pickQuietHours(true), child: const Text('Start')),
                    TextButton(onPressed: () => _pickQuietHours(false), child: const Text('End')),
                  ],
                ),
              ),
              Text(
                'These preferences are saved, but scheduled notifications are not wired up yet in this build.',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SectionHeader(title: 'About'),
              packageInfoAsync.when(
                data: (info) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Version'),
                  subtitle: Text('${info.version} (build ${info.buildNumber})'),
                ),
                loading: () => const ListTile(contentPadding: EdgeInsets.zero, title: Text('Version'), subtitle: Text('...')),
                error: (e, st) => const SizedBox.shrink(),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Open-source licenses'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showLicensePage(context: context, applicationName: 'Norevya'),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Privacy policy'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showPlaceholderDoc(
                  'Privacy Policy',
                  'Norevya is local-first: your books, notes, journal, and learning goals are stored only on '
                      'this device. The optional AI workspace sends data off-device only when you explicitly '
                      'use it, using your own API key. A full privacy policy will be published before public '
                      'release — this is a placeholder.',
                ),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Terms'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showPlaceholderDoc(
                  'Terms',
                  'Terms of use will be published before public release — this is a placeholder.',
                ),
              ),
              const SizedBox(height: NorevyaSpacing.xxl),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(child: Text('Could not load settings: $error')),
      ),
    );
  }
}
