/// {@template log_in_with_google_failure}
/// Thrown during the sign in with google process if a failure occurs.
/// https://pub.dev/documentation/firebase_auth/latest/firebase_auth/FirebaseAuth/signInWithCredential.html
/// {@endtemplate}
class LogInAnonymousFailure implements Exception {
  final String code;

  const LogInAnonymousFailure([
    this.message = 'Login Failed. Please try again.',
    this.code = 'unknown',
  ]);

  /// Create an authentication message
  /// from a firebase authentication exception code.
  factory LogInAnonymousFailure.fromCode(String code) {
    switch (code) {
      case 'operation-not-allowed':
        return LogInAnonymousFailure(
          "Anonymous auth hasn't been enabled for this project.",
          code,
        );
      default:
        return LogInAnonymousFailure(
          'Login Failed. Please try again.',
          code,
        );
    }
  }

  /// The associated error message.
  final String message;
}
