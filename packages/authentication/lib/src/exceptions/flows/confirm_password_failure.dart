class ConfirmPasswordResetFailure implements Exception {
  final String message;

  const ConfirmPasswordResetFailure(this.message);

  factory ConfirmPasswordResetFailure.fromCode(String code) {
    switch (code) {
      case 'expired-action-code':
        return const ConfirmPasswordResetFailure(
          'The action code has expired.',
        );
      case 'invalid-action-code':
        return const ConfirmPasswordResetFailure(
          'The action code is invalid. It may be malformed or has already been used.',
        );
      case 'user-disabled':
        return const ConfirmPasswordResetFailure(
          'The user corresponding to the action code has been disabled.',
        );
      case 'user-not-found':
        return const ConfirmPasswordResetFailure(
          'There is no user corresponding to the action code.',
        );
      case 'weak-password':
        return const ConfirmPasswordResetFailure(
          'The new password is not strong enough.',
        );
      default:
        return const ConfirmPasswordResetFailure(
          'Password reset failed. Please try again.',
        );
    }
  }
}
