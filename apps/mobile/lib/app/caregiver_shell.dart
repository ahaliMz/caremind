import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/l10n/l10n.dart';
import '../core/navigation/tab_reselect.dart';
import '../core/responsive/text_scale.dart';
import '../features/alerts/presentation/widgets/sos_watcher.dart';

/// The caregiver's bottom navigation: Home, Medicine, Memory, More (Decision
/// Record). The only place that builds the nav bar; each tab keeps its own
/// stack. Back at another tab's root returns to Home first.
class CaregiverShell extends ConsumerWidget {
  const CaregiverShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _select(WidgetRef ref, int index) {
    HapticFeedback.selectionClick();
    final reselected = index == navigationShell.currentIndex;
    if (reselected) ref.read(tabReselectProvider.notifier).reselect(index);
    navigationShell.goBranch(index, initialLocation: reselected);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final onHome = navigationShell.currentIndex == 0;
    return PopScope(
      canPop: onHome,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) navigationShell.goBranch(0);
      },
      // Not a Scaffold on purpose: Flutter shows a snackbar only on the
      // outermost Scaffold, so a shell Scaffold would draw it over the page's
      // own button (New Reminder, New Medicine). Each page's Scaffold is the
      // outermost one instead and lifts the snackbar above its button.
      child: Material(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: Column(
          children: [
            Expanded(
              // The nav bar below owns the bottom safe area. Keyboard insets
              // stay, so the keyboard covers the nav bar instead of lifting
              // it, and the page resizes itself (9B-F).
              child: MediaQuery.removePadding(
                context: context,
                removeBottom: true,
                child: SosWatcher(child: navigationShell),
              ),
            ),
            // As Scaffold's bottom bar slot: no status bar inset on top, and
            // the gesture bar inset kept while the keyboard is up, so the bar
            // keeps its height behind the keyboard.
            MediaQuery(
              data: _navBarInsets(MediaQuery.of(context)),
              child: _NavBar(
                navigationShell: navigationShell,
                onSelect: (i) => _select(ref, i),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

MediaQueryData _navBarInsets(MediaQueryData data) {
  final bar = data.removePadding(removeTop: true);
  if (bar.viewInsets.bottom == 0) return bar;
  return bar.copyWith(
    padding: bar.padding.copyWith(bottom: bar.viewPadding.bottom),
  );
}

class _NavBar extends StatelessWidget {
  const _NavBar({required this.navigationShell, required this.onSelect});

  final StatefulNavigationShell navigationShell;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ClampedTextScale(
      child: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: onSelect,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: l10n.tabHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.medication_outlined),
            selectedIcon: const Icon(Icons.medication_rounded),
            label: l10n.tabMedicine,
          ),
          NavigationDestination(
            icon: const Icon(Icons.photo_library_outlined),
            selectedIcon: const Icon(Icons.photo_library_rounded),
            label: l10n.tabMemory,
          ),
          NavigationDestination(
            icon: const Icon(Icons.grid_view_outlined),
            selectedIcon: const Icon(Icons.grid_view_rounded),
            label: l10n.tabMore,
          ),
        ],
      ),
    );
  }
}
