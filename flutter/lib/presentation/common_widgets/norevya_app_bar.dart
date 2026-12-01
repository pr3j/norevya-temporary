import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:norevya/routing/route_paths.dart';

class NorevyaAppBar extends StatelessWidget implements PreferredSizeWidget {
  const NorevyaAppBar({
    super.key,
    required this.title,
    this.showSettingsAction = true,
    this.showAiAction = true,
    this.extraActions,
  });

  final String title;
  final bool showSettingsAction;
  final bool showAiAction;
  final List<Widget>? extraActions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title),
      actions: [
        ...?extraActions,
        if (showAiAction)
          IconButton(
            tooltip: 'AI workspace (optional)',
            icon: const Icon(Icons.forum_outlined),
            onPressed: () => context.push(RoutePaths.aiChat),
          ),
        if (showSettingsAction)
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(RoutePaths.settings),
          ),
      ],
    );
  }
}
