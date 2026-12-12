import 'package:caremind/core/navigation/app_paths.dart';
import 'package:caremind/core/navigation/navigator_keys.dart';
import 'package:caremind/features/auth/data/auth_repository_impl.dart';
import 'package:caremind/features/auth/domain/auth_repository.dart';
import 'package:caremind/features/auth/presentation/auth_routes.dart';
import 'package:caremind/features/auth/presentation/modals/forgot_password_dialog.dart';
import 'package:caremind/features/auth/presentation/pages/auth_page.dart';
import 'package:caremind/features/auth/presentation/state/session_controller.dart';
import 'package:caremind/core/error/failure.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/auth_fakes.dart';
import '../../helpers/test_app.dart';

void main() {
  late FakeAuthRepository repo;

  GoRouter router(String location) => GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: location,
    routes: [...authRoutes()],
  );

  Widget app(GoRouter r, {double scale = 1.0}) => routerTestApp(
    router: r,
    textScale: scale,
    overrides: [
      authRepositoryProvider.overrideWithValue(repo),
      sessionEffectsProvider.overrideWithValue(FakeSessionEffects()),
    ],
  );

  setUp(() => repo = FakeAuthRepository());

  /// A tall phone, so a form's buttons are on screen without scrolling tricks.
  void phone(WidgetTester tester) {
    useTestWindow(tester, testSizes.last);
    addTearDown(tester.view.reset);
  }

  testWidgets('both tabs fit every size and text scale', (tester) async {
    addTearDown(tester.view.reset);
    for (final tab in AuthTab.values) {
      for (final size in testSizes) {
        for (final scale in testScales) {
          useTestWindow(tester, size);
          await tester.pumpWidget(
            app(router(AppPaths.loginTab(tab)), scale: scale),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$tab $size x$scale');
          await tester.pumpWidget(const SizedBox());
        }
      }
    }
  });

  testWidgets('the bare /login opens sign-in and keeps where to go', (
    tester,
  ) async {
    final r = router(AppPaths.loginFrom('/elderly/calm'));
    await tester.pumpWidget(app(r));
    await tester.pumpAndSettle();
    expect(find.byType(AuthPage), findsOneWidget);
    expect(r.state.uri.path, '/login/sign-in');
    expect(r.state.uri.queryParameters['from'], '/elderly/calm');
  });

  testWidgets(
    'switching tabs keeps typed text, the location follows, no back entry',
    (tester) async {
      phone(tester);
      final r = router(AppPaths.loginTab(AuthTab.signIn));
      await tester.pumpWidget(app(r));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'nira@caremind.app');

      await tester.tap(find.text('নিবন্ধন'));
      await tester.pumpAndSettle();
      expect(r.state.uri.path, '/login/sign-up');
      expect(find.text('নতুন অ্যাকাউন্ট তৈরি'), findsOneWidget);
      expect(r.canPop(), isFalse, reason: 'replace adds no history');

      await tester.tap(find.text('লগইন').first);
      await tester.pumpAndSettle();
      expect(r.state.uri.path, '/login/sign-in');
      expect(find.text('nira@caremind.app'), findsOneWidget);
    },
  );

  testWidgets('a wrong password shows its message and keeps the input', (
    tester,
  ) async {
    phone(tester);
    repo.signInError = const UnauthorizedFailure();
    await tester.pumpWidget(app(router(AppPaths.loginTab(AuthTab.signIn))));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'nira@caremind.app');
    await tester.enterText(find.byType(TextField).at(1), 'wrong1');
    await tester.ensureVisible(find.text('লগইন করুন'));
    await tester.tap(find.text('লগইন করুন'));
    await tester.pumpAndSettle();
    expect(
      find.text('ভুল ইমেইল বা পাসওয়ার্ড। অনুগ্রহ করে সঠিক তথ্য দিন।'),
      findsOneWidget,
    );
    expect(find.text('nira@caremind.app'), findsOneWidget);
  });

  testWidgets(
    'forgot password: email step, then the code step via ?step=, then done',
    (tester) async {
      phone(tester);
      final r = router(AppPaths.loginTab(AuthTab.signIn));
      await tester.pumpWidget(app(r));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'nira@caremind.app');
      await tester.ensureVisible(find.text('পাসওয়ার্ড ভুলে গেছেন?'));
      await tester.tap(find.text('পাসওয়ার্ড ভুলে গেছেন?'));
      await tester.pumpAndSettle();
      expect(find.byType(ForgotPasswordDialog), findsOneWidget);
      expect(r.state.uri.path, '/login/sign-in/forgot-password');

      await tester.tap(find.text('পরবর্তী ধাপ'));
      await tester.pumpAndSettle();
      expect(r.state.uri.queryParameters['step'], 'reset');
      expect(repo.calls, contains('requestReset:nira@caremind.app'));

      final dialogFields = find.descendant(
        of: find.byType(ForgotPasswordDialog),
        matching: find.byType(TextField),
      );
      await tester.enterText(dialogFields.at(0), '123456');
      await tester.enterText(dialogFields.at(1), 'secret1');
      await tester.enterText(dialogFields.at(2), 'secret1');
      await tester.ensureVisible(find.text('পাসওয়ার্ড পরিবর্তন'));
      await tester.tap(find.text('পাসওয়ার্ড পরিবর্তন'));
      await tester.pumpAndSettle();
      expect(find.byType(ForgotPasswordDialog), findsNothing);
      expect(r.state.uri.path, '/login/sign-in');
      expect(repo.lastResetEmail, 'nira@caremind.app');
    },
  );

  testWidgets('a link to the second step without a code shows the first', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(router(AppPaths.forgotPassword(step: ResetStep.reset))),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AuthPage, skipOffstage: false), findsOneWidget);
    expect(find.text('পরবর্তী ধাপ'), findsOneWidget);
  });

  testWidgets('the reset dialog fits at text scale 2.0 on the smallest phone', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    useTestWindow(tester, testSizes.first);
    repo.resetChannel = ResetChannel.caregiver;
    final r = router(AppPaths.loginTab(AuthTab.signIn));
    await tester.pumpWidget(app(r, scale: 2.0));
    await tester.pumpAndSettle();
    r.push(AppPaths.forgotPassword());
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byType(ForgotPasswordDialog),
        matching: find.byType(TextField),
      ),
      'nira@caremind.app',
    );
    await tester.tap(find.text('পরবর্তী ধাপ'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
