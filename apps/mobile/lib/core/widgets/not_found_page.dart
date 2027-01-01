import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

import '../l10n/l10n.dart';
import '../navigation/app_paths.dart';
import 'app_buttons.dart';
import 'app_state_views.dart';
import 'app_bar_title.dart';

/// The router's error page: an unknown or stale location.
class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: AppBarTitle(l10n.notFoundTitle)),
      body: AppEmptyView(
        icon: Iconsax.discover,
        message: l10n.notFoundMessage,
        // The redirect sends a signed-in person on to their own home.
        action: AppFilledButton(
          label: l10n.goHome,
          icon: Iconsax.home_25,
          onPressed: () => context.go(AppPaths.splash),
        ),
      ),
    );
  }
}
