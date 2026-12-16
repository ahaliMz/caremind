import 'package:caremind/core/animations/slide_fade_page_transitions_builder.dart';
import 'package:caremind/core/l10n/app_localizations.dart';
import 'package:caremind/core/navigation/app_paths.dart';
import 'package:caremind/core/navigation/app_route.dart';
import 'package:caremind/core/navigation/navigator_keys.dart';
import 'package:caremind/core/utils/clock.dart';
import 'package:caremind/core/voice/speech_input.dart';
import 'package:caremind/core/voice/speech_output.dart';
import 'package:caremind/features/activities/data/activities_repository_impl.dart';
import 'package:caremind/features/ai_chat/data/chat_repository_impl.dart';
import 'package:caremind/features/ai_chat/presentation/chat_routes.dart';
import 'package:caremind/features/calm/data/calm_repository_impl.dart';
import 'package:caremind/features/calm/presentation/calm_routes.dart';
import 'package:caremind/features/mood/data/mood_repository_impl.dart';
import 'package:caremind/features/mood/presentation/mood_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'activity_fakes.dart';
import 'calm_fakes.dart';
import 'chat_fakes.dart';
import 'mood_fakes.dart';

/// Stand-in for a role's home screen under which the chat is mounted.
class StubHome extends StatelessWidget {
  const StubHome({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) =>
      Scaffold(body: Center(child: Text(label)));
}

/// The chat routes exactly as the app mounts them, under stub role homes.
GoRouter buildChatTestRouter({String initialLocation = '/elderly/chat'}) =>
    GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: initialLocation,
      routes: [
        appRoute(
          path: AppPaths.elderlyHome,
          showBottomNav: false,
          builder: (_, _) => const StubHome(label: 'elderly home'),
          routes: [chatRoute(ChatOwner.elderly), calmRoute()],
        ),
        appRoute(
          path: AppPaths.caregiverHome,
          showBottomNav: false,
          builder: (_, _) => const StubHome(label: 'caregiver home'),
          routes: [chatRoute(ChatOwner.caregiver), ...caregiverMoodRoutes()],
        ),
      ],
    );

/// A theme close to the app's, without runtime font downloads.
final ThemeData testTheme = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0D9488)),
  pageTransitionsTheme: const PageTransitionsTheme(
    builders: {TargetPlatform.android: SlideFadePageTransitionsBuilder()},
  ),
);

/// The app shell for tests. No global text-scale clamp on purpose: the layout
/// itself must survive 2.0 (CLAUDE.md 9A-G).
Widget chatTestApp({
  required GoRouter router,
  required FakeChatRepository repository,
  FakeMoodRepository? moodRepository,
  FakeCalmRepository? calmRepository,
  DateTime? now,
  FakeSpeechInput? speechIn,
  FakeSpeechOutput? speechOut,
  double textScale = 1.0,
  Locale locale = const Locale('bn'),
}) {
  return ProviderScope(
    overrides: [
      chatRepositoryProvider.overrideWithValue(repository),
      moodRepositoryProvider.overrideWithValue(
        moodRepository ?? FakeMoodRepository(),
      ),
      activitiesRepositoryProvider.overrideWithValue(
        FakeActivitiesRepository(),
      ),
      calmRepositoryProvider.overrideWithValue(
        calmRepository ?? FakeCalmRepository(),
      ),
      // A fixed clock: the same day and time in every run.
      nowProvider.overrideWith(
        (ref) => Stream.value(now ?? DateTime(2026, 12, 13, 10, 30)),
      ),
      speechInputProvider.overrideWithValue(speechIn ?? FakeSpeechInput()),
      speechOutputProvider.overrideWithValue(speechOut ?? FakeSpeechOutput()),
      tzOffsetProvider.overrideWithValue(() => 360),
    ],
    child: MaterialApp.router(
      routerConfig: router,
      theme: testTheme,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
    ),
  );
}
