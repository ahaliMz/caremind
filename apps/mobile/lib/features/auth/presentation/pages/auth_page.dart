import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/animations/fade_through_switcher.dart';
import '../../../../core/animations/staggered_reveal.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_language_toggle.dart';
import '../state/password_reset_controller.dart';
import '../state/sign_in_controller.dart';
import '../state/sign_up_controller.dart';
import '../widgets/auth_fields.dart';
import '../widgets/auth_header.dart';
import '../widgets/auth_mode_switcher.dart';
import '../widgets/sign_in_form.dart';
import '../widgets/sign_up_form.dart';

/// Sign in and sign up: one page, one path per tab (`/login/sign-in`,
/// `/login/sign-up`). Full screen, outside the role areas.
class AuthPage extends ConsumerStatefulWidget {
  const AuthPage({super.key, required this.tab, this.from});

  final AuthTab tab;

  /// Where the person was going before sign-in; kept across tab switches.
  final String? from;

  @override
  ConsumerState<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends ConsumerState<AuthPage> {
  // Owned here so switching tabs keeps what was typed (9C-D.2).
  final _signIn = SignInFields();
  final _signUp = SignUpFields();

  @override
  void dispose() {
    _signIn.dispose();
    _signUp.dispose();
    super.dispose();
  }

  void _showTab(AuthTab tab) {
    if (tab == widget.tab) return;
    ref.read(signInControllerProvider.notifier).clearError();
    ref.read(signUpControllerProvider.notifier).clearError();
    context.replace(AppPaths.loginTab(tab, from: widget.from));
  }

  Future<void> _forgotPassword() async {
    ref
        .read(passwordResetControllerProvider.notifier)
        .begin(_signIn.email.text);
    final changed = await context.push<bool>(AppPaths.forgotPassword());
    if (changed != true || !mounted) return;
    _signIn.email.text = ref.read(passwordResetControllerProvider).email;
    _signIn.password.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppLayout.formMaxWidth),
            child: RevealScope(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.sm,
                  AppSpacing.xl,
                  AppSpacing.xl,
                ),
                children: StaggeredReveal.wrapAll([
                  const Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: AppLanguageToggle(),
                  ),
                  const AuthHeader(),
                  const SizedBox(height: AppSpacing.lg),
                  AuthModeSwitcher(selected: widget.tab, onSelected: _showTab),
                  const SizedBox(height: AppSpacing.lg),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: FadeThroughSwitcher(
                        index: widget.tab.index,
                        child: switch (widget.tab) {
                          AuthTab.signIn => SignInForm(
                            fields: _signIn,
                            onForgotPassword: _forgotPassword,
                            onCreateAccount: () => _showTab(AuthTab.signUp),
                          ),
                          AuthTab.signUp => SignUpForm(
                            fields: _signUp,
                            onSignIn: () => _showTab(AuthTab.signIn),
                          ),
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    l10n.authFooter,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
