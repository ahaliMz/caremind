import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../../../core/responsive/text_scale.dart';
import '../../../../core/widgets/app_language_toggle.dart';
import '../state/admin_providers.dart';
import '../widgets/audit_tab.dart';
import '../widgets/templates_tab.dart';
import '../widgets/users_tab.dart';
import '../../../../core/widgets/app_bar_title.dart';

/// The admin panel (`/admin/users`, `/admin/audit`, `/admin/templates`): one
/// host page, one path per tab, switched with `replace`.
class AdminPage extends ConsumerStatefulWidget {
  const AdminPage({super.key, required this.tab});

  final AdminTab tab;

  @override
  ConsumerState<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends ConsumerState<AdminPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(
    length: AdminTab.values.length,
    vsync: this,
    initialIndex: widget.tab.index,
  )..addListener(_onTabChanged);

  void _onTabChanged() {
    if (_tabs.indexIsChanging) return;
    final tab = AdminTab.values[_tabs.index];
    // The location follows the tab without adding back history (9C-D.2).
    if (tab != widget.tab) context.replace(AppPaths.adminTab(tab));
  }

  @override
  void didUpdateWidget(AdminPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_tabs.index != widget.tab.index) _tabs.index = widget.tab.index;
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    ref
      ..invalidate(adminAuditProvider)
      ..invalidate(promptTemplatesProvider);
    await ref.read(adminUsersProvider.notifier).refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tab = widget.tab;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: l10n.homeMenuTooltip,
          icon: const Icon(Icons.menu_rounded),
          onPressed: () => context.push(AppPaths.adminMenu(tab)),
        ),
        titleSpacing: 0,
        title: AppBarTitle(l10n.adminTitle),
        actions: [
          const AppLanguageToggle(),
          IconButton(
            tooltip: l10n.adminRefresh,
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _refresh,
          ),
          IconButton(
            tooltip: l10n.profileTitle,
            icon: const Icon(Icons.person_outline_rounded),
            onPressed: () => context.push(AppPaths.adminProfile(tab)),
          ),
        ],
        bottom: TabBar(
          controller: _tabs,
          tabs: [
            for (final (icon, label) in [
              (Icons.people_outline_rounded, l10n.adminTabUsers),
              (Icons.history_rounded, l10n.adminTabAudit),
              (Icons.article_outlined, l10n.adminTabTemplates),
            ])
              Tab(
                icon: Icon(icon),
                child: ClampedTextScale(
                  child: FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
                ),
              ),
          ],
        ),
      ),
      body: SafeArea(
        top: false,
        child: TabBarView(
          controller: _tabs,
          children: const [UsersTab(), AuditTab(), TemplatesTab()],
        ),
      ),
    );
  }
}
