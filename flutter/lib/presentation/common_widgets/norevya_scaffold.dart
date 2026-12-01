import 'package:flutter/material.dart';
import 'package:norevya/theme/spacing.dart';

class NorevyaScaffold extends StatelessWidget {
  const NorevyaScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.floatingActionButton,
    this.padBody = true,
  });

  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? floatingActionButton;
  final bool padBody;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar,
      floatingActionButton: floatingActionButton,
      body: SafeArea(
        child: padBody
            ? Padding(padding: const EdgeInsets.symmetric(horizontal: NorevyaSpacing.lg), child: body)
            : body,
      ),
    );
  }
}
