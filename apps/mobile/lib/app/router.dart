import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/navigation/app_paths.dart';
import '../core/navigation/app_route.dart';
import '../core/navigation/navigator_keys.dart';
import '../core/widgets/not_found_page.dart';
import '../features/ai_chat/presentation/chat_routes.dart';
import '../features/auth/domain/app_user.dart';
import '../features/auth/domain/session_state.dart';
import '../features/auth/presentation/auth_routes.dart';
import '../features/auth/presentation/state/session_controller.dart';
import '../features/calm/presentation/calm_routes.dart';
import '../features/mood/presentation/mood_routes.dart';
import '../screens/admin_home_screen.dart';
import '../screens/caregiver_add_reminder_screen.dart';
import '../screens/caregiver_adherence_report_screen.dart';
import '../screens/caregiver_alerts_screen.dart';
import '../screens/caregiver_home_screen.dart';
import '../screens/caregiver_medicine_manager_screen.dart';
import '../screens/caregiver_memory_bank_screen.dart';
import '../screens/elderly_home_screen.dart';
import '../screens/elderly_medicines_today_screen.dart';
import '../screens/elderly_reminders_screen.dart';
import '../screens/elderly_timeline_screen.dart';
import '../screens/my_profile_screen.dart';
import 'auth_redirect.dart';
import 'splash_page.dart';

/// Where the app opens. `bootstrap` overrides it with the location of the
/// notification that launched the app, so a cold start lands there directly.
final initialLocationProvider = Provider<String>((ref) => AppPaths.splash);

/// The single router, created once for the app's lifetime (CLAUDE.md 9C-A.4).
final appRouterProvider = Provider<GoRouter>((ref) {
  final session = ValueNotifier<SessionState>(
    ref.read(sessionControllerProvider),
  );
  ref.listen<SessionState>(
    sessionControllerProvider,
    (_, next) => session.value = next,
  );
  final router = createAppRouter(
    session: session,
    initialLocation: ref.read(initialLocationProvider),
  );
  ref.onDispose(() {
    router.dispose();
    session.dispose();
  });
  return router;
});

/// Builds the app's route tree. The one auth redirect follows [session].
///
/// Migration note: role homes and the screens below them are the pre-migration
/// screens, mounted as routes so migrated features navigate through the router.
/// They move into feature folders (and the caregiver tabs into a
/// StatefulShellRoute) one feature at a time.
GoRouter createAppRouter({
  required ValueListenable<SessionState> session,
  String initialLocation = AppPaths.splash,
}) {
  int? elderlyOf(GoRouterState state) =>
      int.tryParse(state.uri.queryParameters[AppPaths.elderlyParam] ?? '');

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: initialLocation,
    refreshListenable: session,
    redirect: (context, state) {
      final current = session.value;
      final role = current.user?.role;
      return authRedirect(
        isLoading: current is SessionRestoring,
        isAuthenticated: current is SignedIn,
        role: role == null || role == UserRole.unknown ? null : role.wire,
        location: state.uri,
      );
    },
    errorBuilder: (context, state) => const NotFoundPage(),
    routes: [
      appRoute(
        path: AppPaths.splash,
        showBottomNav: false,
        builder: (_, _) => const SplashPage(),
      ),
      ...authRoutes(),
      appRoute(
        path: AppPaths.elderlyHome,
        // The elderly person's app has no bottom navigation (Decision Record).
        showBottomNav: false,
        builder: (_, _) => const ElderlyHomeScreen(),
        routes: [
          chatRoute(ChatOwner.elderly),
          calmRoute(),
          appRoute(
            path: 'medicines',
            showBottomNav: false,
            builder: (_, _) => const ElderlyMedicinesTodayScreen(),
          ),
          appRoute(
            path: 'reminders',
            showBottomNav: false,
            builder: (_, _) => const ElderlyRemindersScreen(),
          ),
          appRoute(
            path: 'timeline',
            showBottomNav: false,
            builder: (_, _) => const ElderlyTimelineScreen(),
          ),
          appRoute(
            path: 'profile',
            showBottomNav: false,
            builder: (_, _) => const MyProfileScreen(),
          ),
        ],
      ),
      appRoute(
        path: AppPaths.caregiverHome,
        // The caregiver home still draws its own tab bar until the shell migration.
        showBottomNav: false,
        builder: (_, _) => const CaregiverHomeScreen(),
        routes: [
          chatRoute(ChatOwner.caregiver),
          ...caregiverMoodRoutes(),
          appRoute(
            path: 'medicines',
            showBottomNav: false,
            builder: (_, s) =>
                CaregiverMedicineManagerScreen(initialElderlyId: elderlyOf(s)),
          ),
          appRoute(
            path: 'memories',
            showBottomNav: false,
            builder: (_, s) =>
                CaregiverMemoryBankScreen(initialElderlyId: elderlyOf(s)),
          ),
          appRoute(
            path: 'reminders',
            showBottomNav: false,
            builder: (_, s) =>
                CaregiverAddReminderScreen(initialElderlyId: elderlyOf(s)),
          ),
          appRoute(
            path: 'alerts',
            showBottomNav: false,
            builder: (_, _) => const CaregiverAlertsScreen(),
          ),
          appRoute(
            path: 'report',
            showBottomNav: false,
            builder: (_, s) =>
                CaregiverAdherenceReportScreen(elderlyId: elderlyOf(s)),
          ),
          appRoute(
            path: 'profile',
            showBottomNav: false,
            builder: (_, _) => const MyProfileScreen(),
          ),
        ],
      ),
      appRoute(
        path: AppPaths.adminHome,
        showBottomNav: false,
        builder: (_, _) => const AdminHomeScreen(),
      ),
    ],
  );
}
