import 'package:caremind/core/error/failure.dart';
import 'package:caremind/core/navigation/app_paths.dart';
import 'package:caremind/core/navigation/navigator_keys.dart';
import 'package:caremind/features/admin/data/admin_repository_impl.dart';
import 'package:caremind/features/admin/domain/admin.dart';
import 'package:caremind/features/admin/presentation/admin_routes.dart';
import 'package:caremind/features/auth/data/auth_repository_impl.dart';
import 'package:caremind/features/auth/domain/app_user.dart';
import 'package:caremind/features/auth/presentation/state/session_controller.dart';
import 'package:caremind/features/profile/data/profile_repository_impl.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/auth_fakes.dart';
import '../../helpers/profile_fakes.dart';
import '../../helpers/test_app.dart';

const admin = AppUser(
  id: 1,
  email: 'admin@caremind.app',
  role: UserRole.admin,
  firstName: 'Admin',
);

class FakeAdminRepository implements AdminRepository {
  List<AdminUser> people = const [
    AdminUser(id: 1, email: 'admin@caremind.app', role: UserRole.admin),
    AdminUser(
      id: 2,
      email: 'nira@caremind.app',
      role: UserRole.caregiver,
      firstName: 'Nira',
      lastName: 'Rahman with a very long family name',
    ),
  ];
  List<PromptTemplate> prompts = const [
    PromptTemplate(
      id: 3,
      key: 'reminder_confirmation',
      description: 'Said after a reminder is saved',
      text: 'ঠিক আছে, {time} এ মনে করিয়ে দেব।',
    ),
  ];
  Failure? statusFailure;
  final statusCalls = <String>[];
  final saved = <String>[];

  @override
  Future<List<AdminUser>> users() async => people;

  @override
  Future<List<AuditEntry>> auditLog() async => [
    AuditEntry(
      id: 9,
      action: 'disable_user',
      adminEmail: 'admin@caremind.app',
      targetType: 'user',
      targetId: '2',
      details: '{"email":"nira@caremind.app"}',
      at: DateTime(2026, 12, 13, 10),
    ),
  ];

  @override
  Future<List<PromptTemplate>> templates() async => prompts;

  @override
  Future<void> setActive(int userId, {required bool active}) async {
    statusCalls.add('$userId:$active');
    if (statusFailure case final f?) throw f;
  }

  @override
  Future<void> updateTemplate(int templateId, String text) async =>
      saved.add('$templateId:$text');
}

void main() {
  test('admin payloads are read safely', () {
    final users = AdminRepositoryImpl.parseUsers([
      {'id': 2, 'email': 'n@x', 'role': 'Caregiver', 'is_active': 0},
      {'id': '3', 'email': 'r@x', 'role': 'Elderly', 'is_active': true},
      {'email': 'no id'},
    ]);
    expect(users.map((u) => u.id), [2, 3]);
    expect(users.first.isActive, isFalse);
    expect(users.last.isActive, isTrue);

    final audit = AdminRepositoryImpl.parseAudit({
      'audit_logs': [
        {
          'id': 1,
          'action': 'enable_user',
          'details': {'a': 1},
        },
      ],
      'system_logs': [],
    });
    expect(audit.single.details, '{"a":1}');

    final templates = AdminRepositoryImpl.parseTemplates({
      'templates': [
        {'id': 4, 'template_key': 'k', 'template_text': 't'},
      ],
    });
    expect(templates.single.key, 'k');
  });

  late FakeAdminRepository repo;
  setUp(() => repo = FakeAdminRepository());

  GoRouter router(String location) => GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: location,
    routes: adminRoutes(),
  );

  Widget app(GoRouter r, {double scale = 1.0}) => routerTestApp(
    router: r,
    textScale: scale,
    overrides: [
      adminRepositoryProvider.overrideWithValue(repo),
      authRepositoryProvider.overrideWithValue(
        FakeAuthRepository(saved: admin, server: admin),
      ),
      sessionEffectsProvider.overrideWithValue(FakeSessionEffects()),
      profileRepositoryProvider.overrideWithValue(
        FakeProfileRepository(elderlyProfile),
      ),
    ],
  );

  Future<void> signIn(WidgetTester tester) async {
    await ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    ).read(sessionControllerProvider.notifier).restore();
    await tester.pumpAndSettle();
  }

  testWidgets('every tab, the menu and the editor fit every size', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    for (final location in [
      AppPaths.adminTab(AdminTab.users),
      AppPaths.adminTab(AdminTab.audit),
      AppPaths.adminTab(AdminTab.templates),
      AppPaths.adminMenu(AdminTab.audit),
      AppPaths.adminTemplateEdit(3),
    ]) {
      for (final size in testSizes) {
        for (final scale in testScales) {
          useTestWindow(tester, size);
          await tester.pumpWidget(app(router(location), scale: scale));
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: '$location $size x$scale',
          );
          await tester.pumpWidget(const SizedBox.shrink());
        }
      }
    }
  });

  testWidgets('the bare path opens users; tabs replace the location', (
    tester,
  ) async {
    useTestWindow(tester, testSizes.last);
    addTearDown(tester.view.reset);
    final r = router(AppPaths.adminHome);
    await tester.pumpWidget(app(r));
    await tester.pumpAndSettle();
    expect(r.state.uri.path, AppPaths.adminTab(AdminTab.users));
    await tester.tap(find.text('অডিট লগ'));
    await tester.pumpAndSettle();
    expect(r.state.uri.path, AppPaths.adminTab(AdminTab.audit));
    expect(find.text('disable_user'), findsOneWidget);
    expect(r.canPop(), isFalse);
  });

  testWidgets('a refused status change moves the switch back', (tester) async {
    useTestWindow(tester, testSizes.last);
    addTearDown(tester.view.reset);
    repo.statusFailure = const ServerFailure(500);
    final r = router(AppPaths.adminTab(AdminTab.users));
    await tester.pumpWidget(app(r));
    await tester.pumpAndSettle();
    await signIn(tester);
    // The admin's own account has no switch.
    expect(find.byType(Switch), findsOneWidget);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(repo.statusCalls, ['2:false']);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    expect(find.text('স্ট্যাটাস আপডেট ব্যর্থ হয়েছে।'), findsOneWidget);
  });

  testWidgets('a template is edited in its dialog', (tester) async {
    useTestWindow(tester, testSizes.last);
    addTearDown(tester.view.reset);
    final r = router(AppPaths.adminTab(AdminTab.templates));
    await tester.pumpWidget(app(r));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('টেম্পলেট এডিট করুন'));
    await tester.pumpAndSettle();
    expect(r.state.uri.path, AppPaths.adminTemplateEdit(3));
    final field = find.descendant(
      of: find.byType(Dialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(field, ' ');
    await tester.tap(find.text('আপডেট করুন'));
    await tester.pumpAndSettle();
    expect(find.text('টেম্পলেটের লেখা খালি রাখা যাবে না।'), findsOneWidget);
    await tester.enterText(field, 'নতুন লেখা');
    await tester.tap(find.text('আপডেট করুন'));
    await tester.pumpAndSettle();
    expect(repo.saved, ['3:নতুন লেখা']);
    expect(r.state.uri.path, AppPaths.adminTab(AdminTab.templates));
  });

  testWidgets('the menu returns to the tab it was opened from', (tester) async {
    useTestWindow(tester, testSizes.last);
    addTearDown(tester.view.reset);
    final r = router(AppPaths.adminTab(AdminTab.audit));
    await tester.pumpWidget(app(r));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('মেনু'));
    await tester.pumpAndSettle();
    expect(r.state.uri.path, AppPaths.adminMenu(AdminTab.audit));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(r.state.uri.path, AppPaths.adminTab(AdminTab.audit));
  });
}
