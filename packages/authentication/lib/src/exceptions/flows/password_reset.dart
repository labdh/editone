/// {@template password_reset_failure}
/// Thrown during the password reset process if a failure occurs.
/// https://pub.dev/documentation/firebase_auth/latest/firebase_auth/FirebaseAuth/sendPasswordResetEmail.html
/// {@endtemplate}
class PasswordResetFailure implements Exception {
  /// {@macro password_reset_failure}
  const PasswordResetFailure([
    this.message = 'Password Reset Failed. Please try again.',
  ]);

  /// Create a reset password message
  /// from a firebase authentication exception code.
  factory PasswordResetFailure.fromCode(String code) {
    switch (code) {
      case 'invalid-email':
        return const PasswordResetFailure(
          'The email address is not valid.',
        );
      case 'missing-android-pkg-name':
        return const PasswordResetFailure(
          'An Android package name must be provided if the Android app is required to be installed.',
        );
      case 'missing-continue-uri':
        return const PasswordResetFailure(
          'A continue URL must be provided in the request.',
        );
      case 'missing-ios-bundle-id':
        return const PasswordResetFailure(
          'An iOS Bundle ID must be provided if an App Store ID is provided.',
        );
      case 'invalid-continue-uri':
        return const PasswordResetFailure(
          'The continue URL provided in the request is invalid.',
        );
      case 'unauthorized-continue-uri':
        return const PasswordResetFailure(
          'The domain of the continue URL is not whitelisted. Whitelist the domain in the Firebase console.',
        );
      case 'user-not-found':
        return const PasswordResetFailure(
          'There is no user corresponding to the email address.',
        );
      default:
        return const PasswordResetFailure();
    }
  }

  /// The associated error message.
  final String message;
}
