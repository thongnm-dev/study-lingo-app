import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/di/service_locator.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/widgets/code_field.dart';
import '../../../../core/widgets/inline_error.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../bloc/forgot_password_bloc.dart';
import '../widgets/auth_form_widgets.dart';

/// Password recovery: enter an email → receive and
/// enter a one-time code → set a new password. Owns its [BlocProvider] so the
/// flow's state is scoped here.
class ForgotPasswordPage extends StatelessWidget {
  const ForgotPasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ForgotPasswordBloc>(),
      child: const ForgotPasswordView(),
    );
  }
}

class ForgotPasswordView extends StatelessWidget {
  const ForgotPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).forgotTitle),
        leading: BlocBuilder<ForgotPasswordBloc, ForgotPasswordState>(
          buildWhen: (a, b) => a.step != b.step,
          builder: (context, state) {
            return IconButton(
              icon: const Icon(AppIcons.arrowBack),
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              // On the first/last step, leave the flow; otherwise step back.
              onPressed: state.isSubmitting
                  ? null
                  : () {
                      final canStepBack =
                          state.step == ForgotPasswordStep.verify ||
                          state.step == ForgotPasswordStep.reset;
                      if (canStepBack) {
                        context.read<ForgotPasswordBloc>().add(
                          const ForgotBackRequested(),
                        );
                      } else if (context.canPop()) {
                        context.pop();
                      }
                    },
            );
          },
        ),
      ),
      body: BlocBuilder<ForgotPasswordBloc, ForgotPasswordState>(
        builder: (context, state) {
          return SingleChildScrollView(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _StepIndicator(step: state.step),
                      const SizedBox(height: 28),
                      // Smoothly cross-fade between steps.
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        child: KeyedSubtree(
                          key: ValueKey(state.step),
                          child: switch (state.step) {
                            ForgotPasswordStep.request => const _RequestStep(),
                            ForgotPasswordStep.verify => const _VerifyStep(),
                            ForgotPasswordStep.reset => const _ResetStep(),
                            ForgotPasswordStep.done => const _DoneStep(),
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A 3-dot progress indicator above the active step's form.
class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.step});
  final ForgotPasswordStep step;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // `done` counts as past the 3rd step.
    final activeIndex = switch (step) {
      ForgotPasswordStep.request => 0,
      ForgotPasswordStep.verify => 1,
      ForgotPasswordStep.reset => 2,
      ForgotPasswordStep.done => 3,
    };
    return Row(
      children: List.generate(3, (i) {
        final reached = i <= activeIndex;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: i < 2 ? 8 : 0),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              height: 6,
              decoration: BoxDecoration(
                color: reached ? scheme.primary : scheme.outlineVariant,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        );
      }),
    );
  }
}

// ── Step headers ────────────────────────────────────────────────────────────

class _StepHeader extends StatelessWidget {
  const _StepHeader({required this.title, required this.subtitle});
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 28),
      ],
    );
  }
}

// ── Step 1: request a code ───────────────────────────────────────────────────

class _RequestStep extends StatelessWidget {
  const _RequestStep();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _StepHeader(title: l10n.forgotLink, subtitle: l10n.forgotRequestBody),
        const _DestinationField(),
        const SizedBox(height: 24),
        _SubmitButton(
          label: l10n.forgotSend,
          event: const ForgotOtpRequested(),
          enabled: (state) => state.canRequest,
        ),
      ],
    );
  }
}

class _DestinationField extends StatelessWidget {
  const _DestinationField();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ErrorAfterLeaving(
      builder: (context, hasLeft) =>
          BlocBuilder<ForgotPasswordBloc, ForgotPasswordState>(
            buildWhen: (a, b) =>
                a.destination != b.destination ||
                a.isSubmitting != b.isSubmitting,
            builder: (context, state) => LabeledField(
              label: l10n.fieldEmail,
              child: TextField(
                enabled: !state.isSubmitting,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.email],
                onChanged: (v) => context.read<ForgotPasswordBloc>().add(
                  ForgotDestinationChanged(v),
                ),
                onSubmitted: (_) {
                  if (state.canRequest) {
                    context.read<ForgotPasswordBloc>().add(
                      const ForgotOtpRequested(),
                    );
                  }
                },
                decoration: authFieldDecoration(
                  hint: l10n.fieldEmailHint,
                  icon: AppIcons.email,
                  error:
                      hasLeft &&
                          state.destination.isNotEmpty &&
                          !state.isDestinationValid
                      ? l10n.fieldEmailInvalid
                      : null,
                ),
              ),
            ),
          ),
    );
  }
}

// ── Step 2: verify the code ──────────────────────────────────────────────────

class _VerifyStep extends StatelessWidget {
  const _VerifyStep();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<ForgotPasswordBloc, ForgotPasswordState>(
      builder: (context, state) {
        final bloc = context.read<ForgotPasswordBloc>();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _StepHeader(
              title: l10n.forgotCodeTitle,
              subtitle: l10n.forgotCodeBody(state.destination.trim()),
            ),
            CodeField(
              // A new code starts with an empty field.
              key: ValueKey(state.verificationToken),
              label: l10n.fieldCode,
              readOnly: state.isSubmitting,
              hasError: state.status == ForgotPasswordStatus.failure,
              onChanged: (v) => bloc.add(ForgotCodeChanged(v)),
              onSubmitted: () {
                if (state.canVerify) bloc.add(const ForgotOtpSubmitted());
              },
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: state.isSubmitting
                    ? null
                    : () => bloc.add(const ForgotOtpRequested()),
                icon: const Icon(AppIcons.refresh, size: 20),
                label: Text(l10n.verifyEmailResend),
              ),
            ),
            const SizedBox(height: 12),
            _SubmitButton(
              label: l10n.forgotConfirm,
              event: const ForgotOtpSubmitted(),
              enabled: (state) => state.canVerify,
            ),
          ],
        );
      },
    );
  }
}

// ── Step 3: set a new password ───────────────────────────────────────────────

class _ResetStep extends StatelessWidget {
  const _ResetStep();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _StepHeader(
          title: l10n.forgotResetTitle,
          subtitle: l10n.forgotResetBody,
        ),
        const _NewPasswordField(),
        const SizedBox(height: 12),
        const _ConfirmNewPasswordField(),
        const SizedBox(height: 24),
        _SubmitButton(
          label: l10n.forgotResetTitle,
          event: const ForgotPasswordSubmitted(),
          enabled: (state) => state.canReset,
        ),
      ],
    );
  }
}

class _NewPasswordField extends StatefulWidget {
  const _NewPasswordField();

  @override
  State<_NewPasswordField> createState() => _NewPasswordFieldState();
}

class _NewPasswordFieldState extends State<_NewPasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ErrorAfterLeaving(
      builder: (context, hasLeft) =>
          BlocBuilder<ForgotPasswordBloc, ForgotPasswordState>(
            buildWhen: (a, b) =>
                a.newPassword != b.newPassword ||
                a.isSubmitting != b.isSubmitting,
            builder: (context, state) => LabeledField(
              label: l10n.forgotNewPassword,
              child: TextField(
                enabled: !state.isSubmitting,
                obscureText: _obscure,
                autofillHints: const [AutofillHints.newPassword],
                onChanged: (v) => context.read<ForgotPasswordBloc>().add(
                  ForgotNewPasswordChanged(v),
                ),
                decoration: authFieldDecoration(
                  hint: l10n.fieldPasswordRule,
                  icon: AppIcons.lock,
                  error:
                      hasLeft &&
                          state.newPassword.isNotEmpty &&
                          !state.isPasswordValid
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

class _ConfirmNewPasswordField extends StatefulWidget {
  const _ConfirmNewPasswordField();

  @override
  State<_ConfirmNewPasswordField> createState() =>
      _ConfirmNewPasswordFieldState();
}

class _ConfirmNewPasswordFieldState extends State<_ConfirmNewPasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ErrorAfterLeaving(
      builder: (context, hasLeft) =>
          BlocBuilder<ForgotPasswordBloc, ForgotPasswordState>(
            buildWhen: (a, b) =>
                a.confirmPassword != b.confirmPassword ||
                a.newPassword != b.newPassword ||
                a.isSubmitting != b.isSubmitting,
            builder: (context, state) => LabeledField(
              label: l10n.fieldPasswordConfirm,
              child: TextField(
                enabled: !state.isSubmitting,
                obscureText: _obscure,
                onChanged: (v) => context.read<ForgotPasswordBloc>().add(
                  ForgotConfirmPasswordChanged(v),
                ),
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

// ── Step 4: done ─────────────────────────────────────────────────────────────

class _DoneStep extends StatelessWidget {
  const _DoneStep();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final scheme = theme.colorScheme;
    return Column(
      children: [
        const SizedBox(height: 12),
        Container(
          height: 88,
          width: 88,
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Icon(
            AppIcons.check,
            size: 52,
            color: scheme.onPrimaryContainer,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          l10n.forgotDoneTitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          l10n.forgotDoneBody,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          child: PrimaryButton(
            label: l10n.forgotBackToSignIn,
            // The AuthPage that pushed this is still beneath us — just pop back.
            onPressed: () => context.pop(),
          ),
        ),
      ],
    );
  }
}

/// Submits a step, under the reason why the last try failed.
class _SubmitButton extends StatelessWidget {
  const _SubmitButton({
    required this.label,
    required this.event,
    required this.enabled,
  });

  final String label;
  final ForgotPasswordEvent event;
  final bool Function(ForgotPasswordState state) enabled;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ForgotPasswordBloc, ForgotPasswordState>(
        builder: (context, state) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (state.status == ForgotPasswordStatus.failure)
              InlineError(
                state.errorMessage ?? AppLocalizations.of(context).authFailed,
              ),
            PrimaryButton(
              label: label,
              loading: state.isSubmitting,
              onPressed: enabled(state)
                  ? () => context.read<ForgotPasswordBloc>().add(event)
                  : null,
            ),
          ],
        ),
      );
}
