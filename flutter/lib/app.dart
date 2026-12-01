import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:norevya/routing/app_router.dart';
import 'package:norevya/theme/app_display_preferences_provider.dart';
import 'package:norevya/theme/norevya_theme.dart';
import 'package:norevya/theme/theme_mode_provider.dart';

class NorevyaApp extends ConsumerStatefulWidget {
  const NorevyaApp({super.key, this.initialDeepLink});

  /// A route to push once, right after the router is first built —
  /// used by onboarding's "Add my first book" so the promise in that
  /// button actually matches what happens next.
  final String? initialDeepLink;

  @override
  ConsumerState<NorevyaApp> createState() => _NorevyaAppState();
}

class _NorevyaAppState extends ConsumerState<NorevyaApp> {
  @override
  void initState() {
    super.initState();
    final deepLink = widget.initialDeepLink;
    if (deepLink != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(goRouterProvider).push(deepLink);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeControllerProvider);
    final display = ref.watch(appDisplayPreferencesControllerProvider);
    final router = ref.watch(goRouterProvider);

    return MaterialApp.router(
      title: 'Norevya',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: NorevyaTheme.light(accent: display.accentColor, density: display.density),
      darkTheme: NorevyaTheme.dark(accent: display.accentColor, density: display.density),
      routerConfig: router,
      builder: (context, child) {
        if (child == null) return const SizedBox.shrink();
        // "Reduce motion" globally disables implicit animation durations
        // rather than being wired per-widget everywhere.
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: display.reduceMotion ? true : MediaQuery.of(context).disableAnimations,
          ),
          child: child,
        );
      },
    );
  }
}
