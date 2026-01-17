import 'dart:developer';

import 'package:authentication/src/exceptions/flows/convert_anonymous_to_permanent.dart';
import 'package:authentication/src/exceptions/providers/apple.dart';
import 'package:authentication/src/providers/anonymous.dart';
import 'package:core/repositories/user_provider_details_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:username_gen/username_gen.dart';

class AppleProvider {
  AppleProvider({
    required this.firebaseAuth,
    required this.anonymousProvider,
  });

  FirebaseAuth firebaseAuth;
  AnonymousProvider anonymousProvider;

  /// Starts the Sign In with Apple Flow.
  ///
  /// Throws a [LoginWithAppleFailure] if an exception occurs.
  Future<(User?, String?)> logInWithApple(bool isAnonymousUser) async {
    try {
      late final User? user;

      UserCredential? userCredential;

      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      final oAuthProvider = OAuthProvider('apple.com');
      final credential = oAuthProvider.credential(
        idToken: appleCredential.identityToken,
        accessToken: appleCredential.authorizationCode,
      );

      final existingUser = appleCredential.userIdentifier != null
          ? await UserProviderDetailsRepository().fetchByProviderUID(appleCredential.userIdentifier!)
          : null;

      log('Existing user : $existingUser');
      if (isAnonymousUser && existingUser == null) {
        userCredential = await anonymousProvider.convertAnonymousToPermanent(credential);
        if (userCredential == null) {
          (await firebaseAuth.signInWithProvider(oAuthProvider), appleCredential.userIdentifier);
        }
        await userCredential?.user
            ?.updateDisplayName(userCredential.user?.providerData[0].displayName ?? UsernameGen().generate());
        await userCredential?.user?.updatePhotoURL(userCredential.user?.providerData[0].photoURL ?? '');

        return (firebaseAuth.currentUser, appleCredential.userIdentifier);
      } else {
        UserCredential userCredential = await firebaseAuth.signInWithCredential(credential);
        user = userCredential.user;
        if (user?.displayName == null || user?.displayName == '') {
          await user?.updateDisplayName(UsernameGen().generate());
        }
        return (user, appleCredential.userIdentifier);
      }
    } on FirebaseAuthException catch (error) {
      log(
        error.message ?? 'Caught FirebaseAuthException',
        stackTrace: error.stackTrace,
      );
      throw LogInWithAppleFailure.fromCode(error.code);
    } on ConvertAnonymousToPermanentFailure catch (error, stackTrace) {
      log(
        'Caught exception while converting anonymous to permamnent',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    } catch (error, stackTrace) {
      log(
        'Caught exception',
        error: error,
        stackTrace: stackTrace,
      );
      throw const LogInWithAppleFailure();
    }
  }
}
