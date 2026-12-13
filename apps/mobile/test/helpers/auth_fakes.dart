import 'package:caremind/core/error/failure.dart';
import 'package:caremind/features/auth/domain/app_user.dart';
import 'package:caremind/features/auth/domain/auth_repository.dart';
import 'package:caremind/features/auth/domain/session_effects.dart';

const rahim = AppUser(
  id: 5,
  email: 'rahim@caremind.app',
  role: UserRole.elderly,
  firstName: 'Rahim',
);

const nira = AppUser(
  id: 2,
  email: 'nira@caremind.app',
  role: UserRole.caregiver,
  firstName: 'Nira',
);

/// An in-memory account store. Set the `*Error` fields to make a call fail.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.saved, this.server, this.hasToken});

  AppUser? saved;

  /// What `/me` answers; null means the server ended the session.
  AppUser? server;
  bool? hasToken;

  Failure? currentUserError;
  Failure? signInError;
  Failure? registerError;
  Failure? requestResetError;
  Failure? resetError;
  ResetChannel resetChannel = ResetChannel.email;

  /// The user a sign-in or registration returns.
  AppUser signInUser = nira;

  final calls = <String>[];
  Registration? lastRegistration;
  ResetProof? lastProof;
  String? lastResetEmail;

  @override
  Future<bool> hasSavedSession() async => hasToken ?? saved != null;

  @override
  Future<AppUser?> savedUser() async => saved;

  @override
  Future<AppUser?> currentUser() async {
    calls.add('currentUser');
    if (currentUserError case final error?) throw error;
    return server;
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    calls.add('signIn:$email');
    if (signInError case final error?) throw error;
    return signInUser;
  }

  @override
  Future<AppUser> register(Registration registration) async {
    calls.add('register');
    lastRegistration = registration;
    if (registerError case final error?) throw error;
    return signInUser;
  }

  @override
  Future<ResetChannel> requestPasswordReset(String email) async {
    calls.add('requestReset:$email');
    if (requestResetError case final error?) throw error;
    return resetChannel;
  }

  @override
  Future<void> resetPassword({
    required String email,
    required String newPassword,
    required ResetProof proof,
  }) async {
    calls.add('reset:$email');
    lastResetEmail = email;
    lastProof = proof;
    if (resetError case final error?) throw error;
  }

  @override
  Future<AppUser?> saveUser(Map<String, dynamic> user) async => AppUser(
    id: user['id'] as int,
    email: user['email'] as String,
    role: UserRole.fromWire(user['role']),
    firstName: user['first_name'] as String? ?? '',
  );

  @override
  Future<void> signOut({String? pushToken}) async =>
      calls.add('signOut:$pushToken');

  @override
  Future<void> clearSession() async {
    calls.add('clearSession');
    saved = null;
  }
}

class FakeSessionEffects implements SessionEffects {
  final calls = <String>[];

  @override
  Future<void> onSignedIn() async => calls.add('signedIn');

  @override
  Future<void> onSignedOut() async => calls.add('signedOut');

  @override
  Future<void> onCareSpaceChanged() async => calls.add('careSpaceChanged');

  @override
  Future<String?> pushToken() async => 'push-token';
}
