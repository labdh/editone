class VerifyPhoneNumberFailure implements Exception {
  final String message;
  final String code;

  const VerifyPhoneNumberFailure({
    this.message = 'Login Failed. Please try again.',
    this.code = 'unknown',
  });

  factory VerifyPhoneNumberFailure.fromCode(String code) {
    switch (code) {
      case 'account-exists-with-different-credential':
        return VerifyPhoneNumberFailure(
          code: code,
          message:
              'An account with the provided phone number already exists with a different credential. You should ask the user to sign in using one of the other methods.',
        );
      case 'invalid-credential':
        return VerifyPhoneNumberFailure(
          code: code,
          message: 'The provided credential is malformed or has expired.',
        );
      case 'operation-not-allowed':
        return VerifyPhoneNumberFailure(
          code: code,
          message:
              'The type of account corresponding to the credential is not enabled. Enable the account type in the Firebase Console under the Auth tab.',
        );
      case 'user-disabled':
        return VerifyPhoneNumberFailure(
          code: code,
          message: 'The user corresponding to the given credential has been disabled.',
        );
      case 'user-not-found':
        return VerifyPhoneNumberFailure(
          code: code,
          message: 'No user corresponds to the provided phone number.',
        );
      case 'wrong-password':
        return VerifyPhoneNumberFailure(
          code: code,
          message: 'The provided verification code is invalid for the given phone number.',
        );
      case 'invalid-verification-code':
        return VerifyPhoneNumberFailure(
          code: code,
          message: 'The provided verification code is not valid.',
        );
      case 'invalid-verification-id':
        return VerifyPhoneNumberFailure(
          code: code,
          message: 'The provided verification ID is not valid.',
        );
      case 'missing-verification-code':
        return VerifyPhoneNumberFailure(
          code: code,
          message: 'The phone auth credential was created with an empty SMS verification code.',
        );
      case 'invalid-phone-number':
        return VerifyPhoneNumberFailure(
          code: code,
          message: 'Invalid mobile number',
        );
      case 'too-many-requests':
        return VerifyPhoneNumberFailure(
          code: code,
          message: 'Too many attempts. Please try again later.',
        );
      default:
        return VerifyPhoneNumberFailure(
          code: code,
          message: 'Phone number authentication failed. Please try again.',
        );
    }
  }
}
