import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/widgets/code_field.dart';
import '../../../../core/widgets/inline_error.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/mascot.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../bloc/auth_bloc.dart';
import 'social_sign_in_button.dart';

/// Mascots at the top of the welcome and sign-in pages. Kept low so the form
/// fits on a small phone.
class AuthBannerHeader extends StatelessWidget {
  const AuthBannerHeader({
    super.key,
    required this.topInset,
    this.showName = false,
  });

  /// Height of the status bar. The page reads it, because a scaffold with an
  /// app bar reports none to its body.
  final double topInset;
  final bool showName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(24, topInset + 4, 24, 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            scheme.primaryContainer,
            scheme.primaryContainer.withValues(alpha: 0.35),
          ],
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Column(
        children: [
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Mascot(languageCode: 'en', size: 56),
              Mascot(languageCode: 'ja', size: 56),
              Mascot(languageCode: 'zh', size: 56),
            ],
          ),
          if (showName)
            Text(
              AppConstants.appName,
              style: theme.textTheme.titleLarge?.copyWith(
                color: scheme.onPrimaryContainer,
              ),
            ),
        ],
      ),
    );
  }
}

/// A sign-in page: the banner under a see-through app bar, and a scrolling
/// form at a readable width.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    extendBodyBehindAppBar: true,
    appBar: AppBar(
      backgroundColor: Colors.transparent,
      foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
      // Signing out opens the sign-in page with nothing under it.
      leading: BackButton(
        onPressed: () =>
            context.canPop() ? context.pop() : context.go(RouteNames.welcome),
      ),
    ),
    body: SingleChildScrollView(
      child: Column(
        children: [
          AuthBannerHeader(topInset: MediaQuery.paddingOf(context).top),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: child,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// A question and the link that answers it, such as "No account yet? Sign up".
class AuthSwitchLink extends StatelessWidget {
  const AuthSwitchLink({
    super.key,
    required this.question,
    required this.action,
    required this.onPressed,
  });

  final String question;
  final String action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          question,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        TextButton(onPressed: onPressed, child: Text(action)),
      ],
    );
  }
}

/// Decoration of the sign-in fields.
InputDecoration authFieldDecoration({
  required String hint,
  required IconData icon,
  String? error,
  Widget? suffixIcon,
}) => InputDecoration(
  hintText: hint,
  prefixIcon: Icon(icon),
  suffixIcon: suffixIcon,
  error: error == null ? null : FieldError(error),
);

/// Shows or hides the password in a field.
class ObscureToggle extends StatelessWidget {
  const ObscureToggle({
    super.key,
    required this.obscure,
    required this.onPressed,
  });

  final bool obscure;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return IconButton(
      tooltip: obscure ? l10n.passwordShow : l10n.passwordHide,
      icon: Icon(obscure ? AppIcons.visibility : AppIcons.visibilityOff),
      onPressed: onPressed,
    );
  }
}

class AuthEmailField extends StatelessWidget {
  const AuthEmailField({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Keeps the address when the user comes back from the code step.
    final initialEmail = context.read<AuthBloc>().state.email;
    return ErrorAfterLeaving(
      builder: (context, hasLeft) => BlocBuilder<AuthBloc, AuthState>(
        buildWhen: (a, b) =>
            a.email != b.email || a.isSubmitting != b.isSubmitting,
        builder: (context, state) => LabeledField(
          label: l10n.fieldEmail,
          child: TextFormField(
            initialValue: initialEmail,
            enabled: !state.isSubmitting,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            onChanged: (v) => context.read<AuthBloc>().add(AuthEmailChanged(v)),
            decoration: authFieldDecoration(
              hint: l10n.fieldEmailHint,
              icon: AppIcons.email,
              error: hasLeft && state.email.isNotEmpty && !state.isEmailValid
                  ? l10n.fieldEmailInvalid
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}

class AuthPasswordField extends StatefulWidget {
  const AuthPasswordField({
    super.key,
    this.textInputAction = TextInputAction.done,
  });

  final TextInputAction textInputAction;

  @override
  State<AuthPasswordField> createState() => _AuthPasswordFieldState();
}

class _AuthPasswordFieldState extends State<AuthPasswordField> {
  bool _obscure = true;
  late final String _initialPassword = context.read<AuthBloc>().state.password;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ErrorAfterLeaving(
      builder: (context, hasLeft) => BlocBuilder<AuthBloc, AuthState>(
        buildWhen: (a, b) =>
            a.password != b.password || a.isSubmitting != b.isSubmitting,
        builder: (context, state) => LabeledField(
          label: l10n.fieldPassword,
          child: TextFormField(
            initialValue: _initialPassword,
            enabled: !state.isSubmitting,
            obscureText: _obscure,
            autofillHints: const [AutofillHints.password],
            textInputAction: widget.textInputAction,
            onChanged: (v) =>
                context.read<AuthBloc>().add(AuthPasswordChanged(v)),
            onFieldSubmitted: (_) =>
                context.read<AuthBloc>().add(const AuthEmailSubmitted()),
            decoration: authFieldDecoration(
              hint: state.isLogin
                  ? l10n.fieldPasswordHint
                  : l10n.fieldPasswordRule,
              icon: AppIcons.lock,
              error:
                  hasLeft && state.password.isNotEmpty && !state.isPasswordValid
                  ? l10n.fieldPasswordRule
                  : null,
              suffixIcon: ObscureToggle(
                obscure: _obscure,
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AuthConfirmPasswordField extends StatefulWidget {
  const AuthConfirmPasswordField({super.key});

  @override
  State<AuthConfirmPasswordField> createState() =>
      _AuthConfirmPasswordFieldState();
}

class _AuthConfirmPasswordFieldState extends State<AuthConfirmPasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ErrorAfterLeaving(
      builder: (context, hasLeft) => BlocBuilder<AuthBloc, AuthState>(
        buildWhen: (a, b) =>
            a.confirmPassword != b.confirmPassword ||
            a.password != b.password ||
            a.isSubmitting != b.isSubmitting,
        builder: (context, state) => LabeledField(
          label: l10n.fieldPasswordConfirm,
          child: TextFormField(
            enabled: !state.isSubmitting,
            obscureText: _obscure,
            textInputAction: TextInputAction.done,
            onChanged: (v) =>
                context.read<AuthBloc>().add(AuthConfirmPasswordChanged(v)),
            onFieldSubmitted: (_) =>
                context.read<AuthBloc>().add(const AuthEmailSubmitted()),
            decoration: authFieldDecoration(
              hint: l10n.fieldPasswordConfirmHint,
              icon: AppIcons.lock,
              error:
                  hasLeft &&
                      state.confirmPassword.isNotEmpty &&
                      !state.doPasswordsMatch
                  ? l10n.fieldPasswordMismatch
                  : null,
              suffixIcon: ObscureToggle(
                obscure: _obscure,
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Age and terms checkboxes. Both are required before an account is created.
class AuthConsentFields extends StatefulWidget {
  const AuthConsentFields({super.key});

  @override
  State<AuthConsentFields> createState() => _AuthConsentFieldsState();
}

class _AuthConsentFieldsState extends State<AuthConsentFields> {
  late final _links = {
    for (final path in [RouteNames.terms, RouteNames.privacy])
      path: TapGestureRecognizer()..onTap = () => context.push(path),
  };

  @override
  void dispose() {
    for (final link in _links.values) {
      link.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final terms = l10n.settingsTermsOfService;
    final privacy = l10n.settingsPrivacyPolicy;
    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (a, b) =>
          a.ageConfirmed != b.ageConfirmed ||
          a.termsAccepted != b.termsAccepted ||
          a.isSubmitting != b.isSubmitting,
      builder: (context, state) {
        final bloc = context.read<AuthBloc>();
        void setAge(bool v) => bloc.add(AuthAgeConfirmedChanged(v));
        void setTerms(bool v) => bloc.add(AuthTermsAcceptedChanged(v));
        return Column(
          children: [
            _Consent(
              value: state.ageConfirmed,
              label: l10n.registerAgeConfirm,
              onChanged: state.isSubmitting ? null : setAge,
              child: ExcludeSemantics(child: Text(l10n.registerAgeConfirm)),
            ),
            _Consent(
              value: state.termsAccepted,
              label: l10n.registerAcceptTerms(terms, privacy),
              onChanged: state.isSubmitting ? null : setTerms,
              child: Text.rich(
                TextSpan(
                  // The translation decides where the two links go.
                  children: [
                    for (final part
                        in l10n
                            .registerAcceptTerms('|terms|', '|privacy|')
                            .split('|'))
                      switch (part) {
                        'terms' => _link(terms, RouteNames.terms),
                        'privacy' => _link(privacy, RouteNames.privacy),
                        _ => TextSpan(text: part),
                      },
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  TextSpan _link(String text, String path) => TextSpan(
    text: text,
    recognizer: _links[path],
    style: TextStyle(
      color: Theme.of(context).colorScheme.onPrimaryContainer,
      fontWeight: FontWeight.w600,
      decoration: TextDecoration.underline,
    ),
  );
}

/// A checkbox whose text also toggles it, except where the text is a link.
class _Consent extends StatelessWidget {
  const _Consent({
    required this.value,
    required this.label,
    required this.onChanged,
    required this.child,
  });

  final bool value;
  final String label;
  final ValueChanged<bool>? onChanged;
  final Widget child;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Checkbox(
        value: value,
        semanticLabel: label,
        onChanged: onChanged == null ? null : (v) => onChanged!(v ?? false),
      ),
      Expanded(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: onChanged == null ? null : () => onChanged!(!value),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: child,
          ),
        ),
      ),
    ],
  );
}

/// Second step of sign-up: the 6-digit code sent by email. The code is checked
/// as soon as the last digit is typed or pasted.
class AuthVerifyEmailStep extends StatelessWidget {
  const AuthVerifyEmailStep({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final bloc = context.read<AuthBloc>();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.verifyEmailTitle, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(l10n.verifyEmailBody(state.email.trim())),
            const SizedBox(height: 24),
            CodeField(
              // A new code starts with an empty field.
              key: ValueKey(state.verificationToken),
              label: l10n.fieldCode,
              readOnly: state.isSubmitting,
              hasError: state.status == AuthStatus.failure,
              onChanged: (v) => bloc.add(AuthCodeChanged(v)),
            ),
            const SizedBox(height: 12),
            if (state.status == AuthStatus.failure)
              InlineError(state.errorMessage ?? l10n.authFailed),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: state.isSubmitting
                      ? null
                      : () => bloc.add(const AuthEmailSubmitted()),
                  child: Text(l10n.verifyEmailResend),
                ),
                TextButton(
                  onPressed: state.isSubmitting
                      ? null
                      : () => bloc.add(const AuthEmailChangeRequested()),
                  child: Text(l10n.verifyEmailChange),
                ),
              ],
            ),
            if (state.isSubmitting) const LinearProgressIndicator(),
          ],
        );
      },
    );
  }
}

/// Submits the form, under the reason why the last try failed.
class AuthSubmitButton extends StatelessWidget {
  const AuthSubmitButton({super.key, required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => BlocBuilder<AuthBloc, AuthState>(
    builder: (context, state) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state.status == AuthStatus.failure)
          InlineError(
            state.errorMessage ?? AppLocalizations.of(context).authFailed,
          ),
        PrimaryButton(
          label: label,
          loading: state.isSubmitting,
          onPressed: state.canSubmit
              ? () => context.read<AuthBloc>().add(const AuthEmailSubmitted())
              : null,
        ),
      ],
    ),
  );
}

class AuthOrDivider extends StatelessWidget {
  const AuthOrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = scheme.outlineVariant;
    return Row(
      children: [
        Expanded(child: Divider(color: color)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'hoặc tiếp tục với',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
        Expanded(child: Divider(color: color)),
      ],
    );
  }
}

class AuthSocialButtons extends StatelessWidget {
  const AuthSocialButtons({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (a, b) => a.isSubmitting != b.isSubmitting,
      builder: (context, state) {
        final bloc = context.read<AuthBloc>();
        return Column(
          children: [
            SocialSignInButton(
              label: 'Tiếp tục với Google',
              icon: AppIcons.google,
              iconColor: AppColors.googleBrand,
              onPressed: state.isSubmitting
                  ? null
                  : () => bloc.add(const AuthGooglePressed()),
            ),
            const SizedBox(height: 12),
            SocialSignInButton(
              label: 'Tiếp tục với Facebook',
              icon: AppIcons.facebook,
              iconColor: AppColors.facebookBrand,
              onPressed: state.isSubmitting
                  ? null
                  : () => bloc.add(const AuthFacebookPressed()),
            ),
          ],
        );
      },
    );
  }
}
