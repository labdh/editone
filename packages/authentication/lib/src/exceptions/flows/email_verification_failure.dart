class EmailVerificationFailure implements Exception {
  const EmailVerificationFailure([this.message = 'Too many attempts! Please try again in few minutes.']);

  /// Create an email verification failure from a Firebase authentication exception code.
  factory EmailVerificationFailure.fromCode(String code) {
    switch (code) {
      case 'invalid-email':
        return const EmailVerificationFailure(
          'The email address is not valid.',
        );
      case 'user-disabled':
        return const EmailVerificationFailure(
          'This user account has been disabled. Please contact support for help.',
        );
      case 'user-not-found':
        return const EmailVerificationFailure(
          'The user account associated with the email address is not found. Please create an account.',
        );
      case 'invalid-verification-code':
        return const EmailVerificationFailure(
          'The email verification code is invalid or has expired. Please request a new verification code.',
        );
      case 'invalid-verification-id':
        return const EmailVerificationFailure(
          'The email verification ID is invalid. Please try again.',
        );
      case 'missing-verification-code':
        return const EmailVerificationFailure(
          'The email verification code is missing. Please enter the verification code.',
        );
      case 'missing-verification-id':
        return const EmailVerificationFailure(
          'The email verification ID is missing. Please try again.',
        );
      default:
        return const EmailVerificationFailure();
    }
  }

  /// The associated error message.
  final String message;
}
