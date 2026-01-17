/// {@template log_in_with_email_and_password_failure}
/// Thrown during the login process if a failure occurs.
/// https://pub.dev/documentation/firebase_auth/latest/firebase_auth/FirebaseAuth/signInWithEmailAndPassword.html
/// {@endtemplate}
class LogInWithEmailAndPasswordFailure implements Exception {
  /// {@macro log_in_with_email_and_password_failure}
  final String code;

  const LogInWithEmailAndPasswordFailure([
    this.message = 'Login Failed. Please try again.',
    this.code = 'unknown',
  ]);

  /// Create an authentication message
  /// from a firebase authentication exception code.
  factory LogInWithEmailAndPasswordFailure.fromCode(String code) {
    switch (code) {
      case 'invalid-email':
        return LogInWithEmailAndPasswordFailure(
          'Email is not valid or badly formatted.',
          code,
        );
      case 'user-disabled':
        return LogInWithEmailAndPasswordFailure(
          'Your account has been disabled. Please contact support for help.',
          code,
        );
      case 'user-not-found':
        return LogInWithEmailAndPasswordFailure(
          'Email is not found, please create an account.',
          code,
        );
      case 'wrong-password':
        return LogInWithEmailAndPasswordFailure(
          'Incorrect password, please try again.',
          code,
        );
      default:
        return LogInWithEmailAndPasswordFailure(
          'Login Failed. Please try again.',
          code,
        );
    }
  }

  /// The associated error message.
  final String message;
}
