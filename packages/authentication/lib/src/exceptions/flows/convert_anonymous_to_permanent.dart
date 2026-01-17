class ConvertAnonymousToPermanentFailure implements Exception {
  final String message;
  final String code;

  const ConvertAnonymousToPermanentFailure([
    this.message = 'Login Failed. Please try again.',
    this.code = 'unknown',
  ]);

  factory ConvertAnonymousToPermanentFailure.fromCode(String code) {
    switch (code) {
      case 'invalid-email':
        return ConvertAnonymousToPermanentFailure(
          'Email is not valid or badly formatted.',
          code,
        );
      case 'user-disabled':
        return ConvertAnonymousToPermanentFailure(
          'Your account has been disabled. Please contact support for help.',
          code,
        );
      case 'email-already-in-use':
        return ConvertAnonymousToPermanentFailure(
          'The email corresponding to the credential already exists.',
          code,
        );
      case 'operation-not-allowed':
        return ConvertAnonymousToPermanentFailure(
          'Operation is not allowed. Please contact support.',
          code,
        );
      case 'weak-password':
        return ConvertAnonymousToPermanentFailure(
          'Please enter a stronger password.',
          code,
        );
      case 'provider-already-linked':
        return ConvertAnonymousToPermanentFailure(
          'The provider has already been linked to the user.',
          code,
        );
      case 'invalid-credential':
        return ConvertAnonymousToPermanentFailure(
          "The provider's credential is not valid.",
          code,
        );
      case 'credential-already-in-use':
        return ConvertAnonymousToPermanentFailure(
          'The account corresponding to the credential already exists.',
          code,
        );
      case 'invalid-verification-code':
        return ConvertAnonymousToPermanentFailure(
          'The verification code is not valid.',
          code,
        );
      case 'invalid-verification-id':
        return ConvertAnonymousToPermanentFailure(
          'The verification ID is not valid.',
          code,
        );
      default:
        return ConvertAnonymousToPermanentFailure(
          'Login Failed. Please try again.',
          code,
        );
    }
  }
}
