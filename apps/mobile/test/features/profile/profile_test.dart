import 'package:caremind/core/error/failure.dart';
import 'package:caremind/core/navigation/app_paths.dart';
import 'package:caremind/core/navigation/app_route.dart';
import 'package:caremind/core/navigation/navigator_keys.dart';
import 'package:caremind/features/auth/data/auth_repository_impl.dart';
import 'package:caremind/features/auth/domain/app_user.dart';
import 'package:caremind/features/auth/presentation/state/session_controller.dart';
import 'package:caremind/features/profile/data/profile_repository_impl.dart';
import 'package:caremind/features/profile/domain/my_profile.dart';
import 'package:caremind/features/profile/presentation/profile_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/auth_fakes.dart';
import '../../helpers/chat_test_app.dart' show StubHome;
import '../../helpers/test_app.dart';

class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository(this.profile);

  MyProfile profile;
  final saves = <ProfileChanges>[];
  final joins = <String>[];
  Failure? saveError;
  Failure? joinError;

  @override
  Future<MyProfile> load() async => profile;

  @override
  Future<void> save(ProfileChanges changes) async {
    if (saveError case final e?) throw e;
    saves.add(changes);
  }

  @override
  Future<void> joinCareSpace(String familyCode) async {
    if (joinError case final e?) throw e;
    joins.add(familyCode);
  }
}

const elderlyProfile = MyProfile(
  email: 'rahim@caremind.app',
  role: UserRole.elderly,
  firstName: 'Rahim',
  lastName: 'Uddin',
  phone: '01700000000',
  careSpaceName: 'Rahman Family with a very long care space name indeed',
  familyCode: 'CARE-7KQ2PM',
  health: ElderlyHealth(
    bloodGroup: 'B+',
    medicalNotes: 'Mild memory loss',
    emergencyContactName: 'Nira',
  ),
);

final list = find
    .descendant(of: find.byType(ListView), matching: find.byType(Scrollable))
    .first;

void main() {
  group('reading and checking the profile', () {
    test('GET /me is parsed per role, unknown values made safe', () {
      final elderly = ProfileRepositoryImpl.parse(const {
        'user': {
          'email': 'r@x.app',
          'role': 'Elderly',
          'first_name': 'Rahim',
          'phone': null,
        },
        'elderly_profile': {'care_level': 'Full Monitor', 'blood_group': 'Z'},
        'care_space_name': 'Home',
        'family_code': 'CARE-1',
      });
      expect(elderly.role, UserRole.elderly);
      expect(elderly.phone, '');
      expect(elderly.health?.careLevel, CareLevel.fullMonitor);
      expect(elderly.health?.bloodGroup, '');
      expect(elderly.familyCode, 'CARE-1');

      final caregiver = ProfileRepositoryImpl.parse(const {
        'user': {'email': 'n@x.app', 'role': 'Caregiver'},
        'elderly_profile': null,
      });
      expect(caregiver.health, isNull);
      expect(
        () => ProfileRepositoryImpl.parse(const {'user': 'x'}),
        throwsA(isA<BadResponseFailure>()),
      );
    });

    test('the first problem is reported', () {
      ProfileChanges changes({String first = 'R', PasswordChange? password}) =>
          ProfileChanges(
            firstName: first,
            lastName: '',
            phone: '',
            password: password,
          );
      PasswordChange pw(String current, String next, String confirmation) =>
          PasswordChange(
            current: current,
            next: next,
            confirmation: confirmation,
          );
      expect(changes(first: ' ').problem, ProfileProblem.firstNameMissing);
      expect(changes().problem, isNull);
      expect(
        changes(password: pw('', 'abcdef', 'abcdef')).problem,
        ProfileProblem.currentPasswordMissing,
      );
      expect(
        changes(password: pw('old', 'abc', 'abc')).problem,
        ProfileProblem.passwordShort,
      );
      expect(
        changes(password: pw('old', 'abcdef', 'abcdeg')).problem,
        ProfileProblem.passwordMismatch,
      );
      expect(changes(password: pw('old', 'abcdef', 'abcdef')).problem, isNull);
    });

    test('PATCH /me sends health and password only when given', () {
      final plain = ProfileRepositoryImpl.body(
        const ProfileChanges(firstName: ' Nira ', lastName: '', phone: ''),
      );
      expect(plain['first_name'], 'Nira');
      expect(plain.containsKey('care_level'), isFalse);
      expect(plain.containsKey('new_password'), isFalse);

      final full = ProfileRepositoryImpl.body(
        const ProfileChanges(
          firstName: 'Rahim',
          lastName: '',
          phone: '',
          health: ElderlyHealth(careLevel: CareLevel.independent),
          password: PasswordChange(
            current: 'old',
            next: 'abcdef',
            confirmation: 'abcdef',
          ),
        ),
      );
      expect(full['care_level'], 'Independent');
      expect(full['current_password'], 'old');
      expect(full['new_password'], 'abcdef');
    });

    test('a care space change rebuilds the session scope', () async {
      final effects = FakeSessionEffects();
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(
            FakeAuthRepository(saved: rahim, server: rahim),
          ),
          sessionEffectsProvider.overrideWithValue(effects),
        ],
      );
      addTearDown(container.dispose);
      await container.read(sessionControllerProvider.notifier).restore();
      final before = container.read(sessionScopeProvider);
      await container
          .read(sessionControllerProvider.notifier)
          .careSpaceChanged();
      final after = container.read(sessionScopeProvider);
      expect(after.userId, before.userId);
      expect(after, isNot(before));
      expect(effects.calls, contains('careSpaceChanged'));
    });
  });

  group('profile page', () {
    late FakeProfileRepository repo;
    late FakeAuthRepository auth;
    late FakeSessionEffects effects;

    setUp(() {
      repo = FakeProfileRepository(elderlyProfile);
      auth = FakeAuthRepository(saved: rahim, server: rahim);
      effects = FakeSessionEffects();
    });

    GoRouter router(String location) => GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: location,
      routes: [
        appRoute(
          path: AppPaths.elderlyHome,
          showBottomNav: false,
          builder: (_, _) => const StubHome(label: 'home'),
          routes: [profileRoute(showBottomNav: false, canSwitchSpace: true)],
        ),
      ],
    );

    Widget app(GoRouter r, {double scale = 1.0}) => routerTestApp(
      router: r,
      textScale: scale,
      overrides: [
        profileRepositoryProvider.overrideWithValue(repo),
        authRepositoryProvider.overrideWithValue(auth),
        sessionEffectsProvider.overrideWithValue(effects),
      ],
    );

    testWidgets('fits every size and text scale, with the dialog', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      for (final location in [
        AppPaths.elderlyProfile,
        AppPaths.elderlyProfileSwitchSpace,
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

    testWidgets('saving checks the form, then saves and reloads the user', (
      tester,
    ) async {
      useTestWindow(tester, testSizes.last);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(app(router(AppPaths.elderlyProfile)));
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextField, 'Rahim'), '');
      final save = find.text('পরিবর্তন সংরক্ষণ করুন');
      await tester.scrollUntilVisible(save, 300, scrollable: list);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(find.text('নামের প্রথম অংশ আবশ্যক।'), findsOneWidget);
      expect(repo.saves, isEmpty);

      await tester.dragUntilVisible(
        find.text('Uddin'),
        list,
        const Offset(0, 300),
      );
      await tester.enterText(find.byType(TextField).first, 'Rahim');
      await tester.scrollUntilVisible(find.text('A+'), 300, scrollable: list);
      await tester.tap(find.text('A+'));
      await tester.scrollUntilVisible(save, 300, scrollable: list);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(repo.saves.single.health?.bloodGroup, 'A+');
      expect(repo.saves.single.password, isNull);
      expect(auth.calls, contains('currentUser'));
      expect(find.text('প্রোফাইল আপডেট করা হয়েছে।'), findsOneWidget);
    });

    testWidgets('a wrong current password keeps the typed form', (
      tester,
    ) async {
      useTestWindow(tester, testSizes.last);
      addTearDown(tester.view.reset);
      repo.saveError = const RequestFailure(
        400,
        'বর্তমান পাসওয়ার্ডটি সঠিক নয়',
      );
      await tester.pumpWidget(app(router(AppPaths.elderlyProfile)));
      await tester.pumpAndSettle();
      final open = find.text('পাসওয়ার্ড পরিবর্তন করুন (ঐচ্ছিক)');
      await tester.scrollUntilVisible(open, 300, scrollable: list);
      await tester.tap(open);
      await tester.pumpAndSettle();
      final fields = find.byType(TextField);
      final count = tester.widgetList(fields).length;
      await tester.enterText(fields.at(count - 3), 'wrong');
      await tester.enterText(fields.at(count - 2), 'abcdef');
      await tester.enterText(fields.at(count - 1), 'abcdef');
      final save = find.text('পরিবর্তন সংরক্ষণ করুন');
      await tester.scrollUntilVisible(save, 300, scrollable: list);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(find.textContaining('সঠিক নয়'), findsOneWidget);
      expect(
        tester.widget<TextField>(fields.at(count - 3)).controller?.text,
        'wrong',
      );
    });

    testWidgets('switching space: empty code, then join and close', (
      tester,
    ) async {
      useTestWindow(tester, testSizes.last);
      addTearDown(tester.view.reset);
      final r = router(AppPaths.elderlyProfile);
      await tester.pumpWidget(app(r));
      await tester.pumpAndSettle();
      final open = find.text('ফ্যামিলি কোড বা সেবাকারী পরিবর্তন করুন');
      await tester.ensureVisible(open);
      await tester.tap(open);
      await tester.pumpAndSettle();
      expect(r.state.uri.path, AppPaths.elderlyProfileSwitchSpace);

      await tester.tap(find.text('স্থানান্তরিত হন'));
      await tester.pumpAndSettle();
      expect(find.text('ফ্যামিলি কোড দিন।'), findsOneWidget);

      await tester.enterText(
        find.descendant(
          of: find.byType(Dialog),
          matching: find.byType(TextField),
        ),
        ' care-abc123 ',
      );
      await tester.tap(find.text('স্থানান্তরিত হন'));
      await tester.pumpAndSettle();
      expect(repo.joins.single, ' care-abc123 ');
      expect(effects.calls, contains('careSpaceChanged'));
      expect(r.state.uri.path, AppPaths.elderlyProfile);
      expect(
        find.text('নতুন কেয়ার স্পেসে স্থানান্তরিত হয়েছেন।'),
        findsOneWidget,
      );
    });

    testWidgets('a caregiver sees no health or space switch', (tester) async {
      useTestWindow(tester, testSizes.last);
      addTearDown(tester.view.reset);
      repo.profile = const MyProfile(
        email: 'nira@caremind.app',
        role: UserRole.caregiver,
        firstName: 'Nira',
      );
      await tester.pumpWidget(app(router(AppPaths.elderlyProfile)));
      await tester.pumpAndSettle();
      expect(find.text('স্বাস্থ্য ও কেয়ার লেভেল'), findsNothing);
      expect(find.text('ফ্যামিলি কোড বা সেবাকারী পরিবর্তন করুন'), findsNothing);
    });
  });
}
