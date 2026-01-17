import 'dart:developer';

import 'package:authentication/src/exceptions/flows/delete_account.dart';
import 'package:authentication/src/exceptions/flows/logout.dart';
import 'package:authentication/src/exceptions/providers/anonymous.dart';
import 'package:authentication/src/providers/anonymous.dart';
import 'package:authentication/src/providers/apple.dart';
import 'package:authentication/src/providers/facebook.dart';
import 'package:authentication/src/providers/gmail.dart';
import 'package:authentication/src/providers/phone.dart';
import 'package:core/constants/app_constants.dart';
import 'package:core/constants/app_flavour.dart';
import 'package:core/models/user_provider_details.dart';
import 'package:core/repositories/user_provider_details_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_flavor/flutter_flavor.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthenticationRepository {
  AuthenticationRepository({
    FirebaseAuth? firebase_auth,
    GoogleSignIn? googleSignIn,
  })  : _firebaseAuth = firebase_auth ?? FirebaseAuth.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn.standard(scopes: ['profile', 'email']);

  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;

  /// Returns the current cached user.
  /// Defaults to [User.empty] if there is no cached user.
  User? get currentUser => _firebaseAuth.currentUser;

  static ActionCodeSettings getActionCodeSettings(String email) {
    if (FlavorConfig.instance.variables[AppConstants.flavor.name] == AppFlavour.production.name) {
      return ActionCodeSettings(
        url: 'https://dashtoon.com/?email=$email',
        dynamicLinkDomain: 'dashtoon.page.link',
        androidPackageName: 'com.dashtoon.video.reels',
        androidInstallApp: true,
        androidMinimumVersion: '12',
        iOSBundleId: 'com.dashtoon.video.reels',
        handleCodeInApp: true,
      );
    } else {
      return ActionCodeSettings(
        url: 'https://dev-web.dashtoon.com/?email=$email',
        dynamicLinkDomain: 'dashtoondev.page.link',
        androidPackageName: 'com.dashtoon.video.reels.dev',
        androidInstallApp: true,
        androidMinimumVersion: '12',
        iOSBundleId: 'com.dashtoon.video.reels.dev',
        handleCodeInApp: true,
      );
    }
  }

  Future<User?> updateUserDisplayName(String displayName) async {
    try {
      final User? currentUser = _firebaseAuth.currentUser;
      if (currentUser != null) {
        await currentUser.updateDisplayName(displayName);
      }
      return currentUser;
    } catch (error, stackTrace) {
      log(
        'Caught an exception while updating user display name',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Signs out the current user which will emit
  /// [User.empty] from the [user] Stream.
  ///
  /// Throws a [LogOutFailure] if an exception occurs.
  Future<User?> logOut() async {
    try {
      await Future.wait([
        _firebaseAuth.signOut(),
        _googleSignIn.signOut(),
      ]);
    } catch (error, stackTrace) {
      log(
        'Caught exception while logging out',
        error: error,
        stackTrace: stackTrace,
      );
      throw LogOutFailure();
    }
    return null;
  }

// add a method to delete the account
  Future<void> deleteAccount() async {
    try {
      await _firebaseAuth.currentUser?.delete();
    } on FirebaseAuthException catch (error) {
      log(
        error.message ?? 'Cauth FirebaseAuthException',
        stackTrace: error.stackTrace,
      );
      throw DeleteAccountFailure();
    } catch (error, stackTrace) {
      log(
        'Caught exception while deleting account',
        error: error,
        stackTrace: stackTrace,
      );
      throw DeleteAccountFailure();
    }
  }

  Future<bool> isLoggedInViaEmail(String email) async {
    try {
      final loginProviders = await UserProviderDetailsRepository().fetchByEmail(email);
      return loginProviders.any((provider) => provider.providerType == ProviderType.email);
    } catch (error, stackTrace) {
      log(
        'Caught exception while checking for email login',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  }

  Future<User?> logInAnonymously() async {
    try {
      return AnonymousProvider(firebaseAuth: _firebaseAuth).logInAnonymously();
    } on FirebaseAuthException catch (error) {
      log(
        error.message ?? 'Caught FirebaseAuthException',
        stackTrace: error.stackTrace,
      );
      throw LogInAnonymousFailure.fromCode(error.code);
    } catch (error, stackTrace) {
      log(
        'Caught exception when logging in anonymously',
        error: error,
        stackTrace: stackTrace,
      );
      throw const LogInAnonymousFailure();
    }
  }

  Future<User?> verifySmsCode(
    String smsCode,
    String verificationId,
    bool isExistingUser,
  ) async {
    final AnonymousProvider anonymousProvider = AnonymousProvider(firebaseAuth: _firebaseAuth);
    final PhoneProvider phoneProvider =
        PhoneProvider(firebaseAuth: _firebaseAuth, anonymousProvider: anonymousProvider);
    return phoneProvider.verifySmsCode(
      smsCode,
      verificationId,
      isExistingUser,
    );
  }

  Future<User?> loginInWithGoogle(bool isAnonymousUser) async {
    final AnonymousProvider anonymousProvider = AnonymousProvider(firebaseAuth: _firebaseAuth);
    final GmailProvider gmailProvider = GmailProvider(
      firebaseAuth: _firebaseAuth,
      googleSignIn: _googleSignIn,
      anonymousProvider: anonymousProvider,
    );
    return gmailProvider.logInWithGoogle(isAnonymousUser);
  }

  Future<(User?, String?)> logInWithFacebook(bool isAnonymousUser) async {
    final AnonymousProvider anonymousProvider = AnonymousProvider(firebaseAuth: _firebaseAuth);
    final FacebookProvider facebookProvider =
        FacebookProvider(anonymousProvider: anonymousProvider, firebaseAuth: _firebaseAuth);

    return facebookProvider.logInWithFacebook(isAnonymousUser);
  }

  Future<(User?, String?)> logInWithApple(bool isAnonymousUser) async {
    final AnonymousProvider anonymousProvider = AnonymousProvider(firebaseAuth: _firebaseAuth);
    final AppleProvider appleProvider =
        AppleProvider(firebaseAuth: _firebaseAuth, anonymousProvider: anonymousProvider);
    return appleProvider.logInWithApple(isAnonymousUser);
  }
}
