import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:norevya/app.dart';
import 'package:norevya/onboarding/onboarding_flow.dart';
import 'package:norevya/onboarding/onboarding_state_provider.dart';

/// Gates the whole app behind a one-time onboarding check. Deliberately
/// simple: no route table involvement, no redirect logic — just "show
/// onboarding, or show the real app," decided once per install.
class AppRoot extends ConsumerStatefulWidget {
  const AppRoot({super.key});

  @override
  ConsumerState<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends ConsumerState<AppRoot> {
  bool _onboardingJustCompleted = false;
  String? _pendingDeepLink;

  @override
  Widget build(BuildContext context) {
    if (_onboardingJustCompleted) {
      return NorevyaApp(initialDeepLink: _pendingDeepLink);
    }

    final onboardingAsync = ref.watch(hasCompletedOnboardingProvider);
    return onboardingAsync.when(
      data: (completed) {
        if (completed) return const NorevyaApp();
        return OnboardingFlow(
          onDone: (deepLink) => setState(() {
            _onboardingJustCompleted = true;
            _pendingDeepLink = deepLink;
          }),
        );
      },
      loading: () => const _SplashScaffold(),
      error: (error, stackTrace) => const NorevyaApp(), // fail open rather than get stuck
    );
  }
}

class _SplashScaffold extends StatelessWidget {
  const _SplashScaffold();

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(body: Center(child: CircularProgressIndicator())),
    );
  }
}
