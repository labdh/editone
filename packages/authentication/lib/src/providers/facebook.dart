import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';
import 'dart:math';

import 'package:authentication/src/exceptions/flows/convert_anonymous_to_permanent.dart';
import 'package:authentication/src/exceptions/providers/facebook.dart';
import 'package:authentication/src/providers/anonymous.dart';
import 'package:core/repositories/user_provider_details_repository.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';

//TODO(a): Facebook is not verified by default.
//User verified check function
class FacebookProvider {
  FacebookProvider({
    required this.firebaseAuth,
    required this.anonymousProvider,
  });

  FirebaseAuth firebaseAuth;
  AnonymousProvider anonymousProvider;

  String _generateNonce([int length = 32]) {
    const charset = '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(length, (_) => charset[random.nextInt(charset.length)]).join();
  }

  /// Returns the sha256 hash of [input] in hex notation.
  String _sha256ofString(String input) {
    final bytes = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Starts the Sign In with Facebook Flow.
  ///
  /// Throws a [LogInWithFacebookFailure] if an exception occurs.
  Future<(User?, String?)> logInWithFacebook(bool isAnonymousUser) async {
    try {
      final rawNonce = _generateNonce();
      final nonce = _sha256ofString(rawNonce);
      final result = await FacebookAuth.instance.login(nonce: nonce);

      final accessToken = result.accessToken;
      if (accessToken == null) {
        throw Exception('Login cancelled');
      }

      final OAuthCredential facebookAuthCredential;

      if (accessToken.type == AccessTokenType.limited) {
        facebookAuthCredential = OAuthProvider('facebook.com').credential(
          idToken: accessToken.tokenString,
          rawNonce: rawNonce,
        );
      } else {
        facebookAuthCredential = FacebookAuthProvider.credential(accessToken.tokenString);
      }

      final Map<String, dynamic> userData = await FacebookAuth.instance.getUserData();
      List<String> methods = [];
      if (userData['email'] != null) {
        final existingProviders = await UserProviderDetailsRepository().fetchByEmail(userData['email'] as String);
        methods = existingProviders.map((provider) => provider.providerId).toList();
      }

      final existingUser = userData['id'] != null
          ? await UserProviderDetailsRepository().fetchByProviderUID(userData['id'] as String)
          : null;

      UserCredential? userCredential;

      if (isAnonymousUser &&
          ((Platform.isIOS && existingUser != null) ||
              (Platform.isAndroid &&
                  existingUser == null &&
                  !(methods.contains('facebook.com') || methods.contains('limited.facebook.com'))))) {
        userCredential = await anonymousProvider.convertAnonymousToPermanent(facebookAuthCredential);
        // if user provider data is not empty update the user data with userData from facebook
        // NOTE: This code updates user data only on the first login. Scope for improvement in the future
        if (userCredential?.user?.providerData.isNotEmpty ?? false) {
          await userCredential?.user?.updateDisplayName((userData['name'] as String?) ?? '');
          await userCredential?.user?.updatePhotoURL((userData['picture']['data']['url'] as String?) ?? '');
          // Fetch and return the updated user object
          return (firebaseAuth.currentUser, (userData["id"] as String?));
        }
      } else {
        userCredential = await firebaseAuth.signInWithCredential(facebookAuthCredential);
        return (userCredential.user, (userData["id"] as String?));
      }
    } on FirebaseAuthException catch (error) {
      developer.log(
        error.message ?? 'Caught FirebaseAuthException',
        stackTrace: error.stackTrace,
      );
      throw LogInWithFacebookFailure.fromCode(error.code);
    } on ConvertAnonymousToPermanentFailure catch (error, stackTrace) {
      developer.log(
        'Caught exception converting anonymous to permament',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    } catch (error, stackTrace) {
      developer.log(
        'Caught exception',
        error: error,
        stackTrace: stackTrace,
      );
      throw const LogInWithFacebookFailure();
    }
    return (null, null);
  }
}
