class VerifySmsCodeFailure implements Exception {
  final String message;
  final String code;

  const VerifySmsCodeFailure({
    this.message = 'SMS Code Verification Failed. Please try again.',
    this.code = 'unknown',
  });

  factory VerifySmsCodeFailure.fromCode(String code) {
    switch (code) {
      case 'invalid-verification-code':
        return VerifySmsCodeFailure(
          code: code,
          message: 'Invalid code',
        );
      case 'expired-verification-code':
        return VerifySmsCodeFailure(
          code: code,
          message: 'Code expired. Please request a new code.',
        );
      // Add more cases for specific error codes as needed
      default:
        return VerifySmsCodeFailure(
          code: code,
          message: 'SMS code verification failed. Please try again.',
        );
    }
  }
}
