import 'dart:developer';

import 'package:authentication/src/exceptions/flows/convert_anonymous_to_permanent.dart';
import 'package:authentication/src/exceptions/providers/anonymous.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AnonymousProvider {
  AnonymousProvider({required this.firebaseAuth});

  FirebaseAuth firebaseAuth;

  /// Sign in Anonymously.
  ///
  /// Throws a [LogInAnonymousFailure] if an exception occurs.
  Future<User?> logInAnonymously() async {
    try {
      final userCredential = await firebaseAuth.signInAnonymously();
      return userCredential.user;
    } on FirebaseAuthException catch (error) {
      log(error.message ?? 'Caught FirebaseAuthException', stackTrace: error.stackTrace);
      throw LogInAnonymousFailure.fromCode(error.code);
    } catch (error, stackTrace) {
      log(
        'Unable to login in anonymously',
        error: error,
        stackTrace: stackTrace,
      );
      throw const LogInAnonymousFailure();
    }
  }

  /// Convert anonymous user to permanent user
  Future<UserCredential?> convertAnonymousToPermanent(
    AuthCredential credential,
  ) async {
    UserCredential? userCredential;
    try {
      userCredential = await firebaseAuth.currentUser?.linkWithCredential(credential);
    } on FirebaseAuthException catch (error) {
      log(
        error.message ?? 'Caught FirebaseAuthException',
        stackTrace: error.stackTrace,
      );
      throw ConvertAnonymousToPermanentFailure.fromCode(error.code);
    } catch (error, stackTrace) {
      log(
        'Unable to convert anonymous to permanent',
        error: error,
        stackTrace: stackTrace,
      );
      throw const ConvertAnonymousToPermanentFailure();
    }
    return userCredential;
  }
}
