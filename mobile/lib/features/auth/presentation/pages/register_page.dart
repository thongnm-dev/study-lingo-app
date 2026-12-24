import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/session_restore.dart';
import '../../../../config/di/service_locator.dart';
import '../../../../config/router/route_names.dart';
import '../../../../l10n/app_localizations.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/auth_form_widgets.dart';

/// Registration screen. Pairs with [LoginPage] through the "Đăng nhập" link
/// at the bottom. Owns its
/// own AuthBloc (scoped to register mode): the form emails a code, then the
/// code step creates the account.
class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AuthBloc>(param1: AuthMode.register),
      child: const _RegisterView(),
    );
  }
}

class _RegisterView extends StatelessWidget {
  const _RegisterView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (a, b) => a.status != b.status,
      listener: (context, state) async {
        if (state.status == AuthStatus.success && state.user != null) {
          final next = await startSession(state.user!, isNewAccount: true);
          if (context.mounted) context.go(next);
        }
      },
      child: AuthScaffold(
        child: BlocSelector<AuthBloc, AuthState, bool>(
          selector: (state) => state.isAwaitingCode,
          builder: (context, isAwaitingCode) => isAwaitingCode
              ? const AuthVerifyEmailStep()
              : const _RegisterForm(),
        ),
      ),
    );
  }
}

class _RegisterForm extends StatelessWidget {
  const _RegisterForm();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AuthEmailField(),
        const SizedBox(height: 12),
        const AuthPasswordField(textInputAction: TextInputAction.next),
        const SizedBox(height: 12),
        const AuthConfirmPasswordField(),
        const SizedBox(height: 8),
        const AuthConsentFields(),
        const SizedBox(height: 16),
        AuthSubmitButton(label: l10n.authCreateAccount),
        const SizedBox(height: 4),
        AuthSwitchLink(
          question: l10n.authHaveAccount,
          action: l10n.authSignIn,
          // Replaces this page, so going back leads to the welcome page.
          onPressed: () => context.pushReplacement(RouteNames.auth),
        ),
      ],
    );
  }
}
