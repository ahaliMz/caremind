import 'package:flutter/material.dart';

import '../../../../core/animations/staggered_reveal.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_spacing.dart';
import '../widgets/breathing_card.dart';
import '../widgets/family_call_card.dart';
import '../widgets/orientation_card.dart';
import '../../../../core/widgets/app_bar_title.dart';

/// The calm space: where and when "now" is, a guided breathing exercise, and the
/// people to call. Full screen, opened from the home, the chat or the mood card.
class CalmPage extends StatelessWidget {
  const CalmPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: AppBarTitle(context.l10n.calmTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.chatMaxWidth),
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg + MediaQuery.paddingOf(context).bottom,
            ),
            children: const [
              StaggeredReveal(child: OrientationCard()),
              SizedBox(height: AppSpacing.lg),
              StaggeredReveal(child: BreathingCard()),
              SizedBox(height: AppSpacing.lg),
              StaggeredReveal(child: FamilyCallCard()),
            ],
          ),
        ),
      ),
    );
  }
}
