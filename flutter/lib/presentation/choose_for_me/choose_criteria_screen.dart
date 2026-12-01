import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:norevya/domain/entities/book.dart';
import 'package:norevya/domain/entities/mood.dart';
import 'package:norevya/presentation/choose_for_me/controllers/recommendation_controller.dart';
import 'package:norevya/presentation/common_widgets/mood_selector.dart';
import 'package:norevya/presentation/common_widgets/norevya_app_bar.dart';
import 'package:norevya/presentation/common_widgets/norevya_scaffold.dart';
import 'package:norevya/presentation/common_widgets/primary_action_button.dart';
import 'package:norevya/presentation/common_widgets/section_header.dart';
import 'package:norevya/domain/services/recommendation/recommendation_criteria.dart';
import 'package:norevya/routing/route_paths.dart';
import 'package:norevya/theme/spacing.dart';

/// Every input here is optional — this screen should be usable with a
/// single tap on "Find my next read" and nothing else filled in.
class ChooseCriteriaScreen extends ConsumerStatefulWidget {
  const ChooseCriteriaScreen({super.key});

  @override
  ConsumerState<ChooseCriteriaScreen> createState() => _ChooseCriteriaScreenState();
}

class _ChooseCriteriaScreenState extends ConsumerState<ChooseCriteriaScreen> {
  final _intentController = TextEditingController();

  ReadingMood? _mood;
  EnergyLevel? _energy;
  AvailableTime? _availableTime;
  ReadingPurpose? _purpose;
  BookFormat? _format;
  FictionPreference? _fictionPreference;
  ContinuityPreference? _continuity;
  ScreenPreference? _screenPreference;
  bool _somethingDifferent = false;

  @override
  void dispose() {
    _intentController.dispose();
    super.dispose();
  }

  Future<void> _findRecommendation() async {
    final criteria = RecommendationCriteria(
      mood: _mood,
      energy: _energy,
      availableTime: _availableTime,
      purpose: _purpose,
      preferredFormat: _format,
      fictionPreference: _fictionPreference,
      continuityPreference: _continuity,
      screenPreference: _screenPreference,
      freeTextIntent: _intentController.text.trim().isEmpty ? null : _intentController.text.trim(),
      somethingDifferent: _somethingDifferent,
    );
    await ref.read(recommendationControllerProvider.notifier).findRecommendation(criteria);
    if (mounted) context.push(RoutePaths.recommendationResult);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(recommendationControllerProvider);

    return NorevyaScaffold(
      appBar: const NorevyaAppBar(title: 'Choose for Me'),
      body: ListView(
        children: [
          const SizedBox(height: NorevyaSpacing.md),
          Text(
            'Tell Norevya as much or as little as you like.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SectionHeader(title: 'How do you feel?'),
          MoodSelector(selected: _mood, onChanged: (m) => setState(() => _mood = m)),
          const SectionHeader(title: 'Energy level'),
          Wrap(
            spacing: NorevyaSpacing.sm,
            children: [
              for (final level in EnergyLevel.values)
                ChoiceChip(
                  label: Text(level.label),
                  selected: _energy == level,
                  onSelected: (s) => setState(() => _energy = s ? level : null),
                ),
            ],
          ),
          const SectionHeader(title: 'How much time do you have?'),
          Wrap(
            spacing: NorevyaSpacing.sm,
            runSpacing: NorevyaSpacing.sm,
            children: [
              for (final time in AvailableTime.values)
                ChoiceChip(
                  label: Text(time.label),
                  selected: _availableTime == time,
                  onSelected: (s) => setState(() => _availableTime = s ? time : null),
                ),
            ],
          ),
          const SectionHeader(title: 'What are you looking for?'),
          Wrap(
            spacing: NorevyaSpacing.sm,
            runSpacing: NorevyaSpacing.sm,
            children: [
              for (final purpose in ReadingPurpose.values)
                ChoiceChip(
                  label: Text(purpose.label),
                  selected: _purpose == purpose,
                  onSelected: (s) => setState(() => _purpose = s ? purpose : null),
                ),
            ],
          ),
          const SectionHeader(title: 'Continue or start new?'),
          Wrap(
            spacing: NorevyaSpacing.sm,
            children: [
              for (final option in ContinuityPreference.values)
                ChoiceChip(
                  label: Text(option.label),
                  selected: _continuity == option,
                  onSelected: (s) => setState(() => _continuity = s ? option : null),
                ),
            ],
          ),
          const SectionHeader(title: 'Format'),
          Wrap(
            spacing: NorevyaSpacing.sm,
            runSpacing: NorevyaSpacing.sm,
            children: [
              for (final format in BookFormat.values)
                ChoiceChip(
                  label: Text(format.label),
                  selected: _format == format,
                  onSelected: (s) => setState(() => _format = s ? format : null),
                ),
            ],
          ),
          const SectionHeader(title: 'Fiction or nonfiction?'),
          Wrap(
            spacing: NorevyaSpacing.sm,
            children: [
              for (final option in FictionPreference.values)
                ChoiceChip(
                  label: Text(option.label),
                  selected: _fictionPreference == option,
                  onSelected: (s) => setState(() => _fictionPreference = s ? option : null),
                ),
            ],
          ),
          const SectionHeader(title: 'Screens'),
          Wrap(
            spacing: NorevyaSpacing.sm,
            children: [
              for (final option in ScreenPreference.values)
                ChoiceChip(
                  label: Text(option.label),
                  selected: _screenPreference == option,
                  onSelected: (s) => setState(() => _screenPreference = s ? option : null),
                ),
            ],
          ),
          const SectionHeader(title: 'Anything else? (optional)'),
          TextField(
            controller: _intentController,
            decoration: const InputDecoration(hintText: "e.g. \"something I can put down easily\""),
            maxLines: 2,
          ),
          const SizedBox(height: NorevyaSpacing.md),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Give me something different'),
            subtitle: const Text("Steps outside your usual picks — still respects your other choices above"),
            value: _somethingDifferent,
            onChanged: (v) => setState(() => _somethingDifferent = v),
          ),
          const SizedBox(height: NorevyaSpacing.lg),
          PrimaryActionButton(
            label: state.isLoading ? 'Thinking...' : 'Find my next read',
            icon: Icons.explore_outlined,
            onPressed: state.isLoading ? null : _findRecommendation,
          ),
          const SizedBox(height: NorevyaSpacing.xxl),
        ],
      ),
    );
  }
}
