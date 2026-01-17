import 'dart:developer';

import 'package:authentication/src/exceptions/exceptions.dart';
import 'package:authentication/src/providers/anonymous.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:username_gen/username_gen.dart';

class PhoneProvider {
  PhoneProvider({
    required this.firebaseAuth,
    required this.anonymousProvider,
  });

  FirebaseAuth firebaseAuth;
  AnonymousProvider anonymousProvider;

  Future<User?> verifySmsCode(
    String smsCode,
    String verificationId,
    bool isExistingUser,
  ) async {
    try {
      final PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );
      UserCredential? userCredential;
      if (!isExistingUser) {
        userCredential = await anonymousProvider.convertAnonymousToPermanent(credential);
      } else {
        userCredential = await firebaseAuth.signInWithCredential(credential);
      }
      if (userCredential?.user?.displayName == null || userCredential?.user?.displayName == '') {
        await userCredential?.user?.updateDisplayName(UsernameGen().generate());
      }
      return userCredential?.user;
    } on FirebaseAuthException catch (error) {
      log(
        error.message ?? 'Caught FirebaseAuthException',
        stackTrace: error.stackTrace,
      );
      throw VerifySmsCodeFailure.fromCode(error.code);
    } on ConvertAnonymousToPermanentFailure catch (error, stackTrace) {
      log(
        'Failed to convert anonymous to permanent',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    } catch (error, stackTrace) {
      log(
        'Error',
        error: error,
        stackTrace: stackTrace,
      );
      throw const VerifySmsCodeFailure();
    }
  }
}
