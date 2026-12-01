import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:norevya/onboarding/onboarding_state_provider.dart';
import 'package:norevya/presentation/common_widgets/primary_action_button.dart';
import 'package:norevya/providers/repository_providers.dart';
import 'package:norevya/routing/route_paths.dart';
import 'package:norevya/theme/spacing.dart';

class _OnboardingSlide {
  const _OnboardingSlide({required this.icon, required this.title, required this.body});
  final IconData icon;
  final String title;
  final String body;
}

const _slides = [
  _OnboardingSlide(
    icon: Icons.explore_outlined,
    title: 'Choose what fits the moment',
    body: 'Tell Norevya how you feel, how much time you have, or what you\'re in the mood for — '
        "it'll help you pick your next book from your own shelf.",
  ),
  _OnboardingSlide(
    icon: Icons.lock_outline,
    title: 'Your library stays yours',
    body: 'Everything you add lives on this device. Nothing is sent anywhere unless you choose '
        'to export it or use the optional AI workspace.',
  ),
  _OnboardingSlide(
    icon: Icons.school_outlined,
    title: 'Build learning paths',
    body: 'Turn a topic you want to learn into stages, linked books, and saved articles or '
        'videos — at your own pace.',
  ),
  _OnboardingSlide(
    icon: Icons.smart_toy_outlined,
    title: 'AI is entirely optional',
    body: 'Norevya works completely without it. If you ever want it, you bring your own key '
        'and decide exactly what gets shared, every time.',
  ),
];

/// Deliberately lives outside go_router — it's a one-time gate shown
/// before the router is ever built, not a navigable destination. See
/// AppRoot for how the two are stitched together.
class OnboardingFlow extends ConsumerStatefulWidget {
  const OnboardingFlow({super.key, required this.onDone});
  final void Function(String? deepLink) onDone;

  @override
  ConsumerState<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends ConsumerState<OnboardingFlow> {
  final _pageController = PageController();
  int _page = 0;
  bool _busy = false;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish({String? deepLink}) async {
    await markOnboardingComplete();
    if (mounted) widget.onDone(deepLink);
  }

  Future<void> _importSampleData() async {
    setState(() => _busy = true);
    await ref.read(sampleDataServiceProvider).seed();
    await _finish();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLast = _page == _slides.length - 1;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.only(right: NorevyaSpacing.md, top: NorevyaSpacing.sm),
                child: TextButton(onPressed: _busy ? null : _finish, child: const Text('Skip')),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (i) => setState(() => _page = i),
                children: [
                  for (final slide in _slides)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: NorevyaSpacing.xl),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(slide.icon, size: 64, color: theme.colorScheme.primary),
                          const SizedBox(height: NorevyaSpacing.xl),
                          Text(slide.title, style: theme.textTheme.headlineSmall, textAlign: TextAlign.center),
                          const SizedBox(height: NorevyaSpacing.md),
                          Text(slide.body, style: theme.textTheme.bodyMedium, textAlign: TextAlign.center),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _slides.length; i++)
                  Container(
                    margin: const EdgeInsets.all(4),
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i == _page ? theme.colorScheme.primary : theme.colorScheme.outlineVariant,
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(NorevyaSpacing.lg),
              child: isLast
                  ? Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: PrimaryActionButton(
                            label: _busy ? 'Setting up...' : 'Import sample books',
                            onPressed: _busy ? null : _importSampleData,
                          ),
                        ),
                        const SizedBox(height: NorevyaSpacing.sm),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: _busy ? null : () => _finish(deepLink: RoutePaths.addBook),
                            child: const Text('Add my first book'),
                          ),
                        ),
                      ],
                    )
                  : SizedBox(
                      width: double.infinity,
                      child: PrimaryActionButton(
                        label: 'Next',
                        onPressed: () => _pageController.nextPage(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeOut,
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
