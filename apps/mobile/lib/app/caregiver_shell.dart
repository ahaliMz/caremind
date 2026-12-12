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
    final l10n = context.l10n;
    final onHome = navigationShell.currentIndex == 0;
    return PopScope(
      canPop: onHome,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) navigationShell.goBranch(0);
      },
      child: Scaffold(
        // The keyboard covers the nav bar instead of lifting it (9B-F).
        resizeToAvoidBottomInset: false,
        body: SosWatcher(child: navigationShell),
        bottomNavigationBar: ClampedTextScale(
          child: NavigationBar(
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: (i) => _select(ref, i),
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
        ),
      ),
    );
  }
}
