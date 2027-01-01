import 'package:caremind/core/error/failure.dart';
import 'package:caremind/core/error/failure_message.dart';
import 'package:caremind/features/auth/data/auth_dtos.dart';
import 'package:caremind/features/auth/data/auth_repository_impl.dart';
import 'package:caremind/features/auth/domain/app_user.dart';
import 'package:caremind/features/auth/domain/auth_repository.dart';
import 'package:caremind/features/auth/domain/session_state.dart';
import 'package:caremind/features/auth/presentation/state/auth_form_state.dart';
import 'package:caremind/features/auth/presentation/state/password_reset_controller.dart';
import 'package:caremind/features/auth/presentation/state/session_controller.dart';
import 'package:caremind/features/auth/presentation/state/sign_in_controller.dart';
import 'package:caremind/features/auth/presentation/state/sign_up_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/auth_fakes.dart';

void main() {
  late FakeAuthRepository repo;
  late FakeSessionEffects effects;
  late ProviderContainer container;

  ProviderContainer make() {
    final c = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(repo),
        sessionEffectsProvider.overrideWithValue(effects),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  setUp(() {
    repo = FakeAuthRepository();
    effects = FakeSessionEffects();
    container = make();
  });

  SessionController session() =>
      container.read(sessionControllerProvider.notifier);

  group('session restore', () {
    test('no saved session: signed out without calling the server', () async {
      await session().restore();
      expect(container.read(sessionControllerProvider), isA<SignedOut>());
      expect(repo.calls, isEmpty);
      expect(effects.calls, isEmpty, reason: 'no clean-up for nobody');
    });

    test(
      'the saved user shows at once and is refreshed from the server',
      () async {
        repo
          ..saved = rahim
          ..server = rahim.copyWith(firstName: 'Rahim Uddin');
        final states = <SessionState>[];
        container.listen(sessionControllerProvider, (_, s) => states.add(s));
        await session().restore();
        expect(states.first, const SignedIn(rahim));
        expect(
          container.read(sessionControllerProvider).user?.firstName,
          'Rahim Uddin',
        );
        expect(effects.calls, ['signedIn']);
      },
    );

    test('offline: the saved session stays', () async {
      repo
        ..saved = rahim
        ..currentUserError = const OfflineFailure();
      await session().restore();
      expect(container.read(sessionControllerProvider), const SignedIn(rahim));
      expect(repo.calls, isNot(contains('clearSession')));
    });

    test(
      'a token without a saved user and no network: signed out, token kept',
      () async {
        repo
          ..hasToken = true
          ..currentUserError = const TimeoutFailure();
        await session().restore();
        expect(container.read(sessionControllerProvider), isA<SignedOut>());
        expect(repo.calls, isNot(contains('clearSession')));
      },
    );

    test('the server ended the session: signed out and cleaned up', () async {
      repo.saved = rahim;
      await session().restore();
      expect(container.read(sessionControllerProvider), isA<SignedOut>());
      expect(effects.calls, ['signedOut']);
      expect(repo.calls, contains('clearSession'));
    });
  });

  group('sign out and expiry', () {
    test(
      'sign-out tells the server with the push token, then cleans up',
      () async {
        repo.saved = rahim;
        repo.server = rahim;
        await session().restore();
        await session().signOut();
        expect(container.read(sessionControllerProvider), isA<SignedOut>());
        expect(
          repo.calls,
          containsAllInOrder(['signOut:push-token', 'clearSession']),
        );
        expect(effects.calls.last, 'signedOut');
      },
    );

    test('an expiry reported twice cleans up once', () async {
      repo.saved = rahim;
      repo.server = rahim;
      await session().restore();
      await Future.wait([
        session().sessionExpired(),
        session().sessionExpired(),
      ]);
      expect(effects.calls.where((c) => c == 'signedOut'), hasLength(1));
    });
  });

  group('sign-in form', () {
    SignInController form() =>
        container.read(signInControllerProvider.notifier);

    setUp(() => container.listen(signInControllerProvider, (_, _) {}));

    test('empty fields never reach the server', () async {
      await form().submit(email: ' ', password: '');
      expect(
        container.read(signInControllerProvider).problem,
        AuthProblem.missingCredentials,
      );
      expect(repo.calls, isEmpty);
    });

    test(
      'wrong password, lock-out and deactivation have their own message',
      () async {
        for (final (failure, problem) in [
          (const UnauthorizedFailure(), AuthProblem.wrongCredentials),
          (const RateLimitedFailure(), AuthProblem.locked),
          (const ForbiddenFailure(), AuthProblem.deactivated),
        ]) {
          repo.signInError = failure;
          await form().submit(email: 'a@b.co', password: 'secret1');
          expect(container.read(signInControllerProvider).problem, problem);
        }
      },
    );

    test('offline keeps the failure for the shared message', () async {
      repo.signInError = const OfflineFailure();
      await form().submit(email: 'a@b.co', password: 'secret1');
      final state = container.read(signInControllerProvider);
      expect(state.failure, isA<OfflineFailure>());
      expect(state.submitting, isFalse);
    });

    test('success signs in', () async {
      await form().submit(email: 'nira@caremind.app', password: 'secret1');
      expect(container.read(sessionControllerProvider), const SignedIn(nira));
      expect(effects.calls, ['signedIn']);
    });

    test('an unsupported account role is signed out again with an explanation', () async {
      repo.signInUser = nira.copyWith(role: UserRole.unknown);
      await form().submit(email: 'unknown@caremind.app', password: 'secret1');
      expect(container.read(sessionControllerProvider), isA<SignedOut>());
      expect(
        container.read(signInControllerProvider).problem,
        AuthProblem.roleWithoutApp,
      );
    });

    test('a second tap while signing in is ignored', () async {
      await Future.wait([
        form().submit(email: 'a@b.co', password: 'secret1'),
        form().submit(email: 'a@b.co', password: 'secret1'),
      ]);
      expect(repo.calls.where((c) => c.startsWith('signIn')), hasLength(1));
    });
  });

  group('sign-up form', () {
    const caregiver = SignUpDraft(
      role: UserRole.caregiver,
      firstName: 'Nira',
      lastName: '',
      email: 'nira@example.com',
      password: 'secret1',
      phone: '01700000000',
      defaultCareSpaceName: 'Nira Family',
    );

    test('rules apply in the order of the fields', () {
      expect(
        SignUpController.validate(
          const SignUpDraft(
            role: UserRole.caregiver,
            firstName: ' ',
            lastName: '',
            email: '',
            password: '',
          ),
        ),
        AuthProblem.missingFirstName,
      );
      expect(
        SignUpController.validate(
          const SignUpDraft(
            role: UserRole.caregiver,
            firstName: 'N',
            lastName: '',
            email: 'nira@',
            password: 'secret1',
          ),
        ),
        AuthProblem.invalidEmail,
      );
      expect(
        SignUpController.validate(
          const SignUpDraft(
            role: UserRole.caregiver,
            firstName: 'N',
            lastName: '',
            email: 'nira@example.com',
            password: '12345',
          ),
        ),
        AuthProblem.shortPassword,
      );
      expect(
        SignUpController.validate(
          const SignUpDraft(
            role: UserRole.caregiver,
            firstName: 'N',
            lastName: '',
            email: 'nira@example.com',
            password: 'secret1',
          ),
        ),
        AuthProblem.missingCaregiverPhone,
      );
      expect(
        SignUpController.validate(
          const SignUpDraft(
            role: UserRole.elderly,
            firstName: 'R',
            lastName: '',
            email: 'r@example.com',
            password: 'secret1',
            age: '72',
            emergencyContact: '017',
          ),
        ),
        AuthProblem.missingFamilyCode,
      );
      expect(SignUpController.validate(caregiver), isNull);
    });

    test('an empty care space name becomes the family name', () {
      final registration =
          SignUpController.registrationFor(caregiver) as CaregiverRegistration;
      expect(registration.careSpaceName, 'Nira Family');
    });

    test('an elderly person registers with the family code', () async {
      container.listen(signUpControllerProvider, (_, _) {});
      await container
          .read(signUpControllerProvider.notifier)
          .submit(
            const SignUpDraft(
              role: UserRole.elderly,
              firstName: 'Rahim',
              lastName: '',
              email: 'rahim@example.com',
              password: 'secret1',
              age: '72',
              emergencyContact: '01700000000',
              familyCode: 'CARE-7KQ2PM',
            ),
          );
      expect(repo.lastRegistration, isA<ElderlyRegistration>());
      expect(
        (repo.lastRegistration! as ElderlyRegistration).familyCode,
        'CARE-7KQ2PM',
      );
      expect(container.read(sessionControllerProvider), isA<SignedIn>());
    });
  });

  group('password reset', () {
    PasswordResetController reset() =>
        container.read(passwordResetControllerProvider.notifier);

    test('a code by email, then the code proves the reset', () async {
      reset().begin(' nira@caremind.app ');
      expect(await reset().requestCode('nira@caremind.app'), isTrue);
      expect(container.read(passwordResetControllerProvider).usesCode, isTrue);
      expect(
        await reset().reset(
          newPassword: 'secret1',
          confirmation: 'secret1',
          code: '123456',
        ),
        isTrue,
      );
      expect(repo.lastProof, isA<CodeProof>());
    });

    test('without a code, phone and family code are required', () async {
      repo.resetChannel = ResetChannel.phoneAndFamilyCode;
      await reset().requestCode('nira@caremind.app');
      expect(container.read(passwordResetControllerProvider).usesCode, isFalse);
      expect(
        await reset().reset(newPassword: 'secret1', confirmation: 'secret1'),
        isFalse,
      );
      expect(
        container.read(passwordResetControllerProvider).form.problem,
        AuthProblem.resetMissingPhone,
      );
      expect(
        await reset().reset(
          newPassword: 'secret1',
          confirmation: 'secret1',
          phone: '017',
          familyCode: 'CARE-1',
        ),
        isTrue,
      );
      expect(repo.lastProof, isA<PhoneProof>());
    });

    test('mismatched passwords and a bad email are caught first', () async {
      expect(await reset().requestCode('not-an-email'), isFalse);
      expect(
        container.read(passwordResetControllerProvider).form.problem,
        AuthProblem.resetInvalidEmail,
      );
      await reset().requestCode('nira@caremind.app');
      await reset().reset(newPassword: 'secret1', confirmation: 'secret2');
      expect(
        container.read(passwordResetControllerProvider).form.problem,
        AuthProblem.resetPasswordMismatch,
      );
      expect(repo.calls.where((c) => c.startsWith('reset:')), isEmpty);
    });
  });

  group('data', () {
    test('a user DTO without an id is not a user', () {
      expect(UserDto.fromJson(const {'email': 'x'}).toDomain(), isNull);
      expect(
        UserDto.fromJson(const {
          'id': '7',
          'email': 'r@x.co',
          'role': 'Elderly',
          'first_name': ' Rahim ',
          'phone': '',
        }).toDomain(),
        const AppUser(
          id: 7,
          email: 'r@x.co',
          role: UserRole.elderly,
          firstName: 'Rahim',
        ),
      );
      expect(UserRole.fromWire('Nurse'), UserRole.unknown);
    });

    test('the reset channel follows what the server sent', () {
      expect(
        ResetRequestDto.fromJson(const {'email_sent': true}).toDomain(),
        ResetChannel.email,
      );
      expect(
        ResetRequestDto.fromJson(const {'caregiver_notified': true}).toDomain(),
        ResetChannel.caregiver,
      );
      expect(
        ResetRequestDto.fromJson(const {}).toDomain(),
        ResetChannel.phoneAndFamilyCode,
      );
    });

    test('bilingual server messages keep the app language part', () {
      const message = 'প্রথম নাম আবশ্যক (First name is required)';
      expect(serverText(message, 'bn'), 'প্রথম নাম আবশ্যক');
      expect(serverText(message, 'en'), 'First name is required');
      expect(serverText('Plain (text)', 'bn'), 'Plain (text)');
      expect(
        serverText('ফ্যামিলি কোড আবশ্যক (Code is required).', 'en'),
        'Code is required',
      );
    });
  });
}
