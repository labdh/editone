/// {@template log_in_with_google_failure}
/// Thrown during the sign in with google process if a failure occurs.
/// https://pub.dev/documentation/firebase_auth/latest/firebase_auth/FirebaseAuth/signInWithCredential.html
/// {@endtemplate}
class LogInWithAppleFailure implements Exception {
  /// {@macro log_in_with_google_failure}
  final String code;

  const LogInWithAppleFailure([
    this.message = 'Login Failed. Please try again.',
    this.code = 'unknown',
  ]);

  /// Create an authentication message
  /// from a firebase authentication exception code.
  factory LogInWithAppleFailure.fromCode(String code) {
    switch (code) {
      case 'account-exists-with-different-credential':
        return LogInWithAppleFailure(
          'Account exists with different credentials.',
          code,
        );
      case 'invalid-credential':
        return LogInWithAppleFailure(
          'The credential received is malformed or has expired.',
          code,
        );
      case 'operation-not-allowed':
        return LogInWithAppleFailure(
          'Operation is not allowed. Please contact support.',
          code,
        );
      case 'user-disabled':
        return LogInWithAppleFailure(
          'Your account has been disabled. Please contact support for help.',
          code,
        );
      case 'user-not-found':
        return LogInWithAppleFailure(
          'Email is not found, please create an account.',
          code,
        );
      case 'wrong-password':
        return LogInWithAppleFailure(
          'Incorrect password, please try again.',
          code,
        );
      case 'invalid-verification-code':
        return LogInWithAppleFailure(
          'The credential verification code received is invalid.',
          code,
        );
      case 'invalid-verification-id':
        return LogInWithAppleFailure(
          'The credential verification ID received is invalid.',
          code,
        );
      default:
        return LogInWithAppleFailure(
          'Login Failed. Please try again.',
          code,
        );
    }
  }

  /// The associated error message.
  final String message;
}
