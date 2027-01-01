import 'package:caremind/app/auth_redirect.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  String? go(
    String location, {
    bool loading = false,
    bool signedIn = true,
    String? role = 'Elderly',
  }) => authRedirect(
    isLoading: loading,
    isAuthenticated: signedIn,
    role: role,
    location: Uri.parse(location),
  );

  test(
    'waits on the splash while the session loads, remembering the target',
    () {
      expect(go('/splash', loading: true), isNull);
      expect(
        go('/elderly/chat', loading: true),
        '/splash?from=%2Felderly%2Fchat',
      );
    },
  );

  test('a signed-out person goes to login, keeping an internal target', () {
    expect(
      go('/elderly/chat/search?q=x', signedIn: false),
      startsWith('/login?from='),
    );
    expect(go('/login', signedIn: false), isNull);
    expect(go('/splash', signedIn: false), '/login');
  });

  test('after sign-in the person lands on the remembered target', () {
    expect(go('/login?from=%2Felderly%2Fchat'), '/elderly/chat');
    expect(go('/splash?from=%2Felderly%2Fchat'), '/elderly/chat');
    expect(go('/splash'), '/elderly');
  });

  test('a target outside the app or outside the role goes home instead', () {
    expect(go('/login?from=https%3A%2F%2Fevil.example'), '/elderly');
    expect(go('/login?from=%2F%2Fevil.example'), '/elderly');
    expect(go('/login?from=%2Fcaregiver%2Fchat'), '/elderly');
    expect(go('/caregiver/chat'), '/elderly');
    expect(go('/elderly/chat', role: 'Caregiver'), '/caregiver/home');
  });

  test('pages of the own role stay where they are', () {
    expect(go('/elderly/chat/message/h1a'), isNull);
    expect(go('/caregiver/chat?elderly=5', role: 'Caregiver'), isNull);
  });

  test('a role without an app home stays on login', () {
    expect(go('/elderly', role: 'Unknown'), '/login');
    expect(go('/login', role: 'Unknown'), isNull);
  });

  test('the sign-in tabs and dialogs are open to signed-out people', () {
    expect(go('/login/sign-up', signedIn: false), isNull);
    expect(go('/login/sign-in/forgot-password', signedIn: false), isNull);
    expect(
      go('/login/sign-in?from=%2Felderly%2Fcalm'),
      '/elderly/calm',
      reason: 'signing in on a tab still lands on the target',
    );
    expect(go('/login/sign-up'), '/elderly');
  });

  test('a login page is never remembered as the target', () {
    expect(go('/login/sign-up', loading: true), '/splash');
  });
}
