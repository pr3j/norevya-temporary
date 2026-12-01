import 'package:flutter/material.dart';

class PrimaryActionButton extends StatelessWidget {
  const PrimaryActionButton({super.key, required this.label, required this.onPressed, this.icon});

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return icon != null
        ? FilledButton.icon(onPressed: onPressed, icon: Icon(icon), label: Text(label))
        : FilledButton(onPressed: onPressed, child: Text(label));
  }
}
