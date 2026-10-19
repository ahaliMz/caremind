import 'package:flutter/material.dart';

/// AppShell provides responsive centering and maxWidth containment
/// so that screens look gorgeous on Web, Desktop, and Tablets,
/// preventing stretched or distorted layouts.
class AppShell extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final Color? backgroundColor;

  const AppShell({
    super.key,
    required this.child,
    this.maxWidth = 520,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
