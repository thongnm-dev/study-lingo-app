import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/session_restore.dart';
import '../../../../config/di/service_locator.dart';
import '../../../../config/router/route_names.dart';
import '../../../../l10n/app_localizations.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/auth_form_widgets.dart';

/// Login screen. Pairs with [RegisterPage] — the "Đăng ký" link at the bottom
/// opens the register route. Owns its own AuthBloc (scoped to login mode) so
/// the form's submit dispatches `signInWithEmail`.
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AuthBloc>(param1: AuthMode.login),
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatelessWidget {
  const _LoginView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (a, b) => a.status != b.status,
      listener: (context, state) async {
        if (state.status == AuthStatus.success && state.user != null) {
          final next = await startSession(state.user!);
          if (context.mounted) context.go(next);
        }
      },
      child: AuthScaffold(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AuthEmailField(),
            const SizedBox(height: 12),
            const AuthPasswordField(),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => context.push(RouteNames.forgotPassword),
                child: Text(l10n.forgotLink),
              ),
            ),
            const SizedBox(height: 16),
            AuthSubmitButton(label: l10n.authSignIn),
            const SizedBox(height: 4),
            AuthSwitchLink(
              question: l10n.authNoAccount,
              action: l10n.authSignUp,
              // Replaces this page, so going back leads to the welcome page.
              onPressed: () => context.pushReplacement(RouteNames.register),
            ),
          ],
        ),
      ),
    );
  }
}
