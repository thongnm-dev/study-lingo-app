part of 'auth_bloc.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthEmailChanged extends AuthEvent {
  const AuthEmailChanged(this.email);
  final String email;

  @override
  List<Object?> get props => [email];
}

class AuthPasswordChanged extends AuthEvent {
  const AuthPasswordChanged(this.password);
  final String password;

  @override
  List<Object?> get props => [password];
}

class AuthConfirmPasswordChanged extends AuthEvent {
  const AuthConfirmPasswordChanged(this.confirmPassword);
  final String confirmPassword;

  @override
  List<Object?> get props => [confirmPassword];
}

class AuthAgeConfirmedChanged extends AuthEvent {
  const AuthAgeConfirmedChanged(this.confirmed);
  final bool confirmed;

  @override
  List<Object?> get props => [confirmed];
}

class AuthTermsAcceptedChanged extends AuthEvent {
  const AuthTermsAcceptedChanged(this.accepted);
  final bool accepted;

  @override
  List<Object?> get props => [accepted];
}

/// The emailed code. Submitted by itself once all 6 digits are in.
class AuthCodeChanged extends AuthEvent {
  const AuthCodeChanged(this.code);
  final String code;

  @override
  List<Object?> get props => [code];
}

/// Leave the code step to correct the email address.
class AuthEmailChangeRequested extends AuthEvent {
  const AuthEmailChangeRequested();
}

/// Submit the email/password form (sign in or sign up depending on mode). On
/// the code step this sends a new code.
class AuthEmailSubmitted extends AuthEvent {
  const AuthEmailSubmitted();
}

class AuthGooglePressed extends AuthEvent {
  const AuthGooglePressed();
}

class AuthFacebookPressed extends AuthEvent {
  const AuthFacebookPressed();
}

class AuthSignOutRequested extends AuthEvent {
  const AuthSignOutRequested();
}
