import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/app_motion.dart';

/// A tap on the bottom-navigation tab that is already selected (CLAUDE.md
/// 9B-A.4): the shell pops the tab to its root, and the root page scrolls its
/// main list to the top.
final tabReselectProvider = NotifierProvider<TabReselect, ({int tab, int tap})>(
  TabReselect.new,
);

class TabReselect extends Notifier<({int tab, int tap})> {
  @override
  ({int tab, int tap}) build() => (tab: -1, tap: 0);

  void reselect(int tab) => state = (tab: tab, tap: state.tap + 1);
}

/// Scrolls the page's primary list to the top when [tab] is tapped again.
class ScrollToTopOnReselect extends ConsumerWidget {
  const ScrollToTopOnReselect({
    super.key,
    required this.tab,
    required this.child,
  });

  final int tab;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(tabReselectProvider, (_, next) {
      if (next.tab != tab) return;
      final controller = PrimaryScrollController.maybeOf(context);
      if (controller == null || !controller.hasClients) return;
      controller.animateTo(
        0,
        duration: AppMotion.scrollToEnd,
        curve: AppMotion.curve,
      );
    });
    return child;
  }
}
