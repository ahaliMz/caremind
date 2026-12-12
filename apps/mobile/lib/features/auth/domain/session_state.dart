import 'app_user.dart';

/// Where the session stands. The router's single redirect reads this.
sealed class SessionState {
  const SessionState();

  AppUser? get user => switch (this) {
    SignedIn(:final user) => user,
    _ => null,
  };
}

/// The saved session is still being read at startup.
final class SessionRestoring extends SessionState {
  const SessionRestoring();
}

final class SignedOut extends SessionState {
  const SignedOut();
}

final class SignedIn extends SessionState {
  const SignedIn(this.user);

  @override
  final AppUser user;

  @override
  bool operator ==(Object other) => other is SignedIn && other.user == user;

  @override
  int get hashCode => user.hashCode;
}
