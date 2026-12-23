part of 'auth_bloc.dart';

enum AuthMode { login, register }

enum AuthStatus { editing, submitting, success, failure }

class AuthState extends Equatable {
  const AuthState({
    this.mode = AuthMode.login,
    this.status = AuthStatus.editing,
    this.email = '',
    this.password = '',
    this.confirmPassword = '',
    this.ageConfirmed = false,
    this.termsAccepted = false,
    this.verificationToken = '',
    this.code = '',
    this.user,
    this.errorMessage,
  });

  final AuthMode mode;
  final AuthStatus status;
  final String email;
  final String password;
  final String confirmPassword;
  final bool ageConfirmed;
  final bool termsAccepted;

  /// Set once the code has been emailed, which moves sign-up to the code step.
  final String verificationToken;
  final String code;
  final AuthUser? user;
  final String? errorMessage;

  bool get isAwaitingCode => verificationToken.isNotEmpty;
  bool get isLogin => mode == AuthMode.login;

  /// Also true after success, while the account loads and the app moves on.
  bool get isSubmitting =>
      status == AuthStatus.submitting || status == AuthStatus.success;

  // Lightweight client-side validation. The repository/backend is still the
  // source of truth — this only gates the submit button and inline hints.
  bool get isEmailValid =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email.trim());
  bool get isPasswordValid =>
      isLogin ? password.isNotEmpty : password.length >= 8;
  bool get isCodeComplete => RegExp(r'^\d{6}$').hasMatch(code);
  bool get doPasswordsMatch => password == confirmPassword;

  bool get canSubmit {
    if (!isEmailValid || !isPasswordValid) return false;
    if (!isLogin && !(doPasswordsMatch && ageConfirmed && termsAccepted)) {
      return false;
    }
    return !isSubmitting;
  }

  AuthState copyWith({
    AuthMode? mode,
    AuthStatus? status,
    String? email,
    String? password,
    String? confirmPassword,
    bool? ageConfirmed,
    bool? termsAccepted,
    String? verificationToken,
    String? code,
    AuthUser? user,
    String? errorMessage,
  }) {
    return AuthState(
      mode: mode ?? this.mode,
      status: status ?? this.status,
      email: email ?? this.email,
      password: password ?? this.password,
      confirmPassword: confirmPassword ?? this.confirmPassword,
      ageConfirmed: ageConfirmed ?? this.ageConfirmed,
      termsAccepted: termsAccepted ?? this.termsAccepted,
      verificationToken: verificationToken ?? this.verificationToken,
      code: code ?? this.code,
      user: user ?? this.user,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    mode,
    status,
    email,
    password,
    confirmPassword,
    ageConfirmed,
    termsAccepted,
    verificationToken,
    code,
    user,
    errorMessage,
  ];
}
