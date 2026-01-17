import 'dart:developer';

import 'package:authentication/src/exceptions/flows/convert_anonymous_to_permanent.dart';
import 'package:authentication/src/exceptions/providers/gmail.dart';
import 'package:authentication/src/providers/anonymous.dart';
import 'package:core/repositories/user_provider_details_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class GmailProvider {
  GmailProvider({
    required this.firebaseAuth,
    required this.googleSignIn,
    required this.anonymousProvider,
  });

  FirebaseAuth firebaseAuth;
  GoogleSignIn googleSignIn;
  AnonymousProvider anonymousProvider;

  /// Starts the Sign In with Google Flow.
  ///
  /// Throws a [LogInWithGoogleFailure] if an exception occurs.
  Future<User?> logInWithGoogle(bool isAnonymousUser) async {
    try {
      await googleSignIn.signOut(); // disconnect() revokes the user permissions too, so we use signOut()

      late final AuthCredential credential;
      GoogleSignInAccount? googleUser;
      googleUser = await googleSignIn.signIn();
      final googleAuth = await googleUser!.authentication;
      credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final existingProviders = await UserProviderDetailsRepository().fetchByEmail(googleUser.email);
      List<String> methods = existingProviders.map((provider) => provider.providerId).toList();
      UserCredential? userCredential;
      if (isAnonymousUser && !methods.contains('google.com')) {
        userCredential = await anonymousProvider.convertAnonymousToPermanent(credential);
        // if user provider data is not empty update the user data with the provider data
        if (userCredential?.user?.providerData.isNotEmpty ?? false) {
          await userCredential?.user?.updateDisplayName(userCredential.user?.providerData[0].displayName ?? '');
          await userCredential?.user?.updatePhotoURL(userCredential.user?.providerData[0].photoURL ?? '');
          // Fetch and return the updated user object
          return firebaseAuth.currentUser;
        }
      } else {
        userCredential = await firebaseAuth.signInWithCredential(credential);
        return userCredential.user;
      }
    } on FirebaseAuthException catch (error) {
      log(
        error.message ?? 'Caught FirebaseAuthException',
        error: error,
        stackTrace: error.stackTrace,
      );
      throw LogInWithGoogleFailure.fromCode(error.code);
    } on ConvertAnonymousToPermanentFailure catch (error, stackTrace) {
      log(
        'Unable to convert anonymous to permanent',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    } catch (error, stackTrace) {
      log(
        'Caught exception while logging in with google',
        error: error,
        stackTrace: stackTrace,
      );
      throw const LogInWithGoogleFailure();
    }
    return null;
  }
}
