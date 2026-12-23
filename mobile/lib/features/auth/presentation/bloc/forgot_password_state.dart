part of 'forgot_password_bloc.dart';

/// Which step of the recovery flow is on screen.
enum ForgotPasswordStep { request, verify, reset, done }

/// Transient status within a step. Widgets switch on this to show a spinner /
/// error; the [ForgotPasswordStep] drives which form is shown.
enum ForgotPasswordStatus { editing, submitting, success, failure }

class ForgotPasswordState extends Equatable {
  const ForgotPasswordState({
    this.step = ForgotPasswordStep.request,
    this.status = ForgotPasswordStatus.editing,
    this.destination = '',
    this.code = '',
    this.newPassword = '',
    this.confirmPassword = '',
    this.verificationToken = '',
    this.resetToken = '',
    this.errorMessage,
  });

  final ForgotPasswordStep step;
  final ForgotPasswordStatus status;
  final String destination;
  final String code;
  final String newPassword;
  final String confirmPassword;

  /// Token returned by `requestOtp`, consumed by `verifyOtp`.
  final String verificationToken;

  /// Token returned by `verifyOtp`, consumed by `resetPassword`.
  final String resetToken;
  final String? errorMessage;

  bool get isSubmitting => status == ForgotPasswordStatus.submitting;

  // Lightweight client-side validation. The repository/backend is still the
  // source of truth — this only gates the action buttons and inline hints.

  bool get isDestinationValid =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(destination.trim());

  /// OTP codes here are 6 digits.
  bool get isCodeValid => RegExp(r'^\d{6}$').hasMatch(code.trim());

  bool get isPasswordValid => newPassword.length >= 8;
  bool get doPasswordsMatch => newPassword == confirmPassword;

  bool get canRequest => isDestinationValid && !isSubmitting;
  bool get canVerify => isCodeValid && !isSubmitting;
  bool get canReset => isPasswordValid && doPasswordsMatch && !isSubmitting;

  ForgotPasswordState copyWith({
    ForgotPasswordStep? step,
    ForgotPasswordStatus? status,
    String? destination,
    String? code,
    String? newPassword,
    String? confirmPassword,
    String? verificationToken,
    String? resetToken,
    String? errorMessage,
  }) {
    return ForgotPasswordState(
      step: step ?? this.step,
      status: status ?? this.status,
      destination: destination ?? this.destination,
      code: code ?? this.code,
      newPassword: newPassword ?? this.newPassword,
      confirmPassword: confirmPassword ?? this.confirmPassword,
      verificationToken: verificationToken ?? this.verificationToken,
      resetToken: resetToken ?? this.resetToken,
      // errorMessage is intentionally not `?? this.errorMessage`: it clears on
      // any non-failure emit so a stale error never lingers.
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    step,
    status,
    destination,
    code,
    newPassword,
    confirmPassword,
    verificationToken,
    resetToken,
    errorMessage,
  ];
}
