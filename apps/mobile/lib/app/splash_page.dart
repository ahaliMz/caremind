import 'package:flutter/material.dart';

import '../core/l10n/l10n.dart';

/// Shown while the saved session is restored; the router moves on by itself.
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Semantics(
          label: context.l10n.loading,
          child: const CircularProgressIndicator.adaptive(),
        ),
      ),
    );
  }
}
