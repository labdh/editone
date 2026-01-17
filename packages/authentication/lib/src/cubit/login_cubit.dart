import 'dart:developer';

import 'package:analytics/enums/analytics_enum.dart';
import 'package:analytics/services/analytics_service.dart';
import 'package:authentication/src/exceptions/exceptions.dart';
import 'package:authentication/src/models/login_type.dart';
import 'package:authentication/src/repository/authentication_repository.dart';
import 'package:authentication/src/widgets/phone_otp_verification.dart';
import 'package:bloc/bloc.dart';
import 'package:component_library/components/snackbar.dart';
import 'package:core/models/requests/user_update_dob_request.dart';
import 'package:core/models/requests/user_update_name_request.dart';
import 'package:core/models/requests/user_update_request.dart';
import 'package:core/models/user_provider_details.dart';
import 'package:core/repositories/user_provider_details_repository.dart';
import 'package:core/repositories/user_repository.dart';
import 'package:email_validator/email_validator.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

part 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._authenticationRepository) : super(const LoginState());

  final AuthenticationRepository _authenticationRepository;

  void referralCodeChanged(String value) {
    emit(
      state.copyWith(
        referralCode: value.trim(),
        errorMessage: '',
      ),
    );
  }

  void emailChanged(String value) {
    emit(
      state.copyWith(
        errorMessage: '',
        email: value,
      ),
    );
  }

  void clearError() {
    emit(
      state.copyWith(
        errorMessage: '',
      ),
    );
  }

  void verifyPhoneNumber(
    BuildContext context,
    String phoneNumber,
    bool isCodeResend,
    Function(bool) callback, {
    bool isBottomSheet = true,
    FocusNode? focusNode,
  }) async {
    emit(state.copyWith(isLoading: true));
    //If the user is already logged in, check if the phone number is already in use
    if (!(FirebaseAuth.instance.currentUser?.isAnonymous ?? true)) {
      final existingUser = await UserProviderDetailsRepository().fetchByPhone(phoneNumber);
      if (existingUser != null) {
        emit(state.copyWith(
          isLoading: false, errorMessage: 'This phone number is already in use',
          // errorLoginType: LoginType.phone,
        ));
        callback(false);
        return;
      }
    }

    await FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: (PhoneAuthCredential credential) async {
        emit(state.copyWith(isLoading: false, smsCode: credential.smsCode, phone: phoneNumber));
      },
      verificationFailed: (FirebaseAuthException e) {
        log(
          e.message ?? 'Phone verification failed',
          error: e,
          stackTrace: e.stackTrace,
        );
        final exception = VerifyPhoneNumberFailure.fromCode(e.code);
        _sendFailureEvent(
          errorName: e.code,
          errorMessage: exception.message,
          // loginMethod: LoginType.phone,
          // position: isBottomSheet ? LoginPosition.bottomSheet : LoginPosition.mainScreen,
          phoneNumber: phoneNumber,
        );
        emit(state.copyWith(
          isLoading: false,
          errorMessage: exception.message,
          // errorLoginType: LoginType.phone,
          smsCode: null,
        ));
        callback(false);
      },
      codeSent: (String verificationId, int? resendToken) {
        emit(state.copyWith(
          isLoading: false,
          verificationId: verificationId,
          resentToken: resendToken,
          errorMessage: '',
          phone: phoneNumber,
          smsCode: null,
          // errorLoginType: null,
        ));
        if (!isCodeResend) {
          showModalBottomSheet<Widget>(
            context: context,
            isScrollControlled: true,
            builder: (context) => PhoneOtp(
              phoneNumber: phoneNumber,
              isBottomSheet: true,
              focusNode: focusNode,
            ),
          );
        }
        callback(true);
      },
      timeout: const Duration(seconds: 60),
      forceResendingToken: state.resentToken,
      codeAutoRetrievalTimeout: (String verificationId) {},
    );
  }

  Future<void> loginWithPhone(
    BuildContext context,
    String smsCode,
    // LoginPosition position,
  ) async {
    emit(state.copyWith(isLoading: true));
    try {
      await _logInWithType(
        LoginType.phone,
        // position,
        () async {
          final existingUser =
              state.phone != null ? await UserProviderDetailsRepository().fetchByPhone(state.phone!) : null;
          User? user =
              await _authenticationRepository.verifySmsCode(smsCode, state.verificationId!, existingUser != null);

          if (user != null) {
            await _upsertUserObj(user, user.providerData[0].providerId);
          }

          emit(
            state.copyWith(
              isLoading: false,
              verificationId: '',
              resentToken: null,
              smsCode: null,
              errorMessage: '',
              newUser: existingUser == null ? true : false,
            ),
          );
        },
      );
    } on VerifySmsCodeFailure catch (e, stackTrace) {
      log(
        e.message,
        error: e,
        stackTrace: stackTrace,
      );
      _sendFailureEvent(
        errorName: 'VerifySmsCodeFailure',
        errorMessage: e.message,
        loginMethod: LoginType.phone,
        errorCode: e.code,
        // position: position,
      );
      emit(
        state.copyWith(
          smsCode: null,
          errorMessage: e.message,
          isLoading: false,
          // errorLoginType: LoginType.phone,
        ),
      );
    } on ConvertAnonymousToPermanentFailure catch (e, stackTrace) {
      log(
        'Failed to convert to permanent',
        error: e,
        stackTrace: stackTrace,
      );
      _sendFailureEvent(
        errorName: 'ConvertAnonymousToPermanentFailure',
        errorMessage: e.message,
        loginMethod: LoginType.phone,
        errorCode: e.code,
        // position: position,
      );
      emit(
        state.copyWith(
          errorMessage: e.message,
          isLoading: false,
          // errorLoginType: LoginType.phone,
        ),
      );
    } catch (e, stackTrace) {
      log(
        'Caught exception',
        error: e,
        stackTrace: stackTrace,
      );
      _sendFailureEvent(
        errorName: 'UnknownError',
        errorMessage: e.toString(),
        loginMethod: LoginType.phone,
        // position: position,
      );
      emit(state.copyWith(
        isLoading: false,
        // errorLoginType: LoginType.phone,
      ));
    }
  }

  Future<void> updateDisplayName(String displayName, BuildContext context) async {
    try {
      emit(state.copyWith(userName: displayName));
      final currentUser = await _authenticationRepository.updateUserDisplayName(displayName);

      // AnalyticsService.instance?.sendEvent(AnalyticsEvents.profileUpdate, {
      //   AnalyticsTrackingProperties.name.name: displayName,
      //   AnalyticsTrackingProperties.type.name:
      //       ProfileUpdateType.displayName.name,
      //   AnalyticsTrackingProperties.position.name:
      //       LoginPosition.bottomSheet.name,
      // });

      final userObj =
          currentUser != null ? await UserProviderDetailsRepository().fetchByProviderUID(currentUser.uid) : null;
      await UserRepository().updateName(UserUpdateNameRequest(userName: displayName));
    } catch (e) {
      _sendFailureEvent(
        errorName: 'DisplayNameUpdateFailure',
        errorMessage: e.toString(),
        // position: LoginPosition.bottomSheet,
      );
      emit(state.copyWith(
        errorMessage: e.toString(),
        isLoading: false,
      ));
    }
  }

  Future<void> updateUserDOB(DateTime birthday) async {
    await UserRepository().updateDOB(UserUpdateDOBRequest(dobEpoch: birthday.millisecondsSinceEpoch));
  }

  bool validateEmail() {
    final isValid = EmailValidator.validate(state.email ?? '');
    if (!isValid) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Please enter a valid email',
          // errorLoginType: LoginType.email,
        ),
      );
      return false;
    }
    return true;
  }

  void passwordChanged(String value) {
    emit(
      state.copyWith(
        password: value,
        errorMessage: '',
      ),
    );
  }

  void userNameChanged(String value) {
    emit(
      state.copyWith(
        userName: value,
        errorMessage: '',
      ),
    );
  }

  Future<void> _logInWithType(
    LoginType type,
    Function login,
  ) async {
    await login();
    if (FirebaseAuth.instance.currentUser != null) {
      AnalyticsService.instance?.sendEvent(AnalyticsEvent.logIn, {
        AnalyticsTrackingProperties.type.name: type.name,
      });
    }
  }

  Future<bool> isLoggedInViaEmail(String email) async {
    emit(state.copyWith(isLoading: true));
    final res = await _authenticationRepository.isLoggedInViaEmail(email);
    emit(state.copyWith(isLoading: false));
    return res;
  }

  Future<void> _upsertUserObj(dynamic user, String providerUID) async {
    UserProviderDetails? providerDetails = await UserProviderDetailsRepository().fetchByProviderUID(providerUID);

    if (providerDetails == null) {
      return await UserRepository().create();
    } else {
      await UserRepository().update(UserUpdateRequest());
    }
  }

  //  Future<void> signUpWithCredentials(
  //    BuildContext? context, [
  //    bool isAnonymousUser = true,
  //  ]) async {
  //    if (state.email?.isEmpty ?? true) {
  //      emit(state.copyWith(
  //          errorMessage: 'Please enter your email', isLoading: false));
  //      return;
  //    }
  //    if (state.password.isEmpty) {
  //      emit(state.copyWith(
  //          errorMessage: 'Please enter your password', isLoading: false));
  //      return;
  //    }
  //    if (state.userName.isEmpty) {
  //      emit(state.copyWith(
  //          errorMessage: 'Please enter your username', isLoading: false));
  //      return;
  //    }

  //    if (!validateEmail()) return;

  //    emit(state.copyWith(isLoading: true));
  //    try {
  //      await _logInWithType(
  //        LoginType.email,
  //        // LoginPosition.bottomSheet,
  //        () async {
  //          dynamic user = await _authenticationRepository.signUp(
  //            name: state.userName,
  //            email: state.email ?? '',
  //            password: state.password,
  //            isAnonymousUser: isAnonymousUser,
  //          );
  //          if (user != null) {
  //          //  AnalyticsService.instance
  //          //      ?.sendEvent(AnalyticsEvents.emailVerificationInitiated, {});
  //          //  _authenticationRepository.sendEmailVerification();

  //            if (context != null) {
  //              final userEmail = user.email ?? '';
  //              // showDashBottomSheet(
  //              //   context: context,
  //              //   child: EmailSignupSuccess(email: userEmail),
  //              //   source: DashBottomSheetSource.emailSignUp,
  //              //   color: kGrey5,
  //              //   padding: EdgeInsets.zero,
  //              // );
  //            }

  //            // await _upsertUserObj(user, null);
  //          }
  //          resetBloc();
  //        },
  //      );
  //    } on SignUpWithEmailAndPasswordFailure catch (e) {
  //      _sendFailureEvent(
  //        errorName: 'SignUpWithEmailAndPasswordFailure',
  //        errorMessage: e.message,
  //        loginMethod: LoginType.email,
  //        failureType: AnalyticsEvents.emailSignupFailure,
  //        errorCode: e.code,
  //      );
  //      emit(
  //        state.copyWith(
  //          errorMessage: e.message,
  //          isLoading: false,
  //          errorLoginType: LoginType.email,
  //        ),
  //      );
  //    } on ConvertAnonymousToPermanentFailure catch (e) {
  //      _sendFailureEvent(
  //        errorName: 'ConvertAnonymousToPermanentFailure',
  //        errorMessage: e.message,
  //        failureType: AnalyticsEvents.emailSignupFailure,
  //        loginMethod: LoginType.email,
  //        errorCode: e.code,
  //      );
  //      emit(
  //        state.copyWith(
  //          errorMessage: e.message,
  //          isLoading: false,
  //          errorLoginType: LoginType.email,
  //        ),
  //      );
  //    } on LogInWithEmailAndPasswordFailure catch (e) {
  //      _sendFailureEvent(
  //        errorName: 'LogInWithEmailAndPasswordFailure',
  //        errorMessage: e.message,
  //        failureType: AnalyticsEvents.emailSignupFailure,
  //        loginMethod: LoginType.email,
  //        errorCode: e.code,
  //      );
  //      emit(
  //        state.copyWith(
  //          errorMessage: e.message,
  //          isLoading: false,
  //          errorLoginType: LoginType.email,
  //        ),
  //      );
  //    } catch (e) {
  //      _sendFailureEvent(
  //        errorName: 'UnknownError',
  //        errorMessage: e.toString(),
  //        failureType: AnalyticsEvents.emailSignupFailure,
  //        loginMethod: LoginType.email,
  //      );
  //      emit(state.copyWith(
  //        isLoading: false,
  //        errorMessage: 'Something went wrong. Please try again later',
  //        errorLoginType: LoginType.email,
  //      ));
  //    }
  //  }

  //  Future<void> logInWithCredentials(
  //      BuildContext context, LoginPosition position,
  //      [bool isAnonymousUser = true]) async {
  //    if (state.email?.isEmpty ?? true) {
  //      emit(state.copyWith(
  //          errorMessage: 'Please enter your email', isLoading: false));
  //      return;
  //    }
  //    if (state.password.isEmpty) {
  //      emit(state.copyWith(
  //          errorMessage: 'Please enter your password', isLoading: false));
  //      return;
  //    }

  //    if (!validateEmail()) return;

  //    emit(state.copyWith(isLoading: true));
  //    try {
  //      await _logInWithType(LoginType.email, position, () async {
  //        firebase_auth.User? user =
  //            await _authenticationRepository.logInWithEmailAndPassword(
  //          email: state.email ?? '',
  //          password: state.password,
  //        );
  //        if (user != null) {
  //          await _upsertUserObj(user, null);
  //        }
  //      });
  //      emit(state.copyWith(isLoading: false));
  //    } on LogInWithEmailAndPasswordFailure catch (e) {
  //      _sendFailureEvent(
  //        errorName: 'LogInWithEmailAndPasswordFailure',
  //        errorMessage: e.message,
  //        loginMethod: LoginType.email,
  //        position: position,
  //        errorCode: e.code,
  //      );
  //      emit(
  //        state.copyWith(
  //          errorMessage: e.message,
  //          isLoading: false,
  //          errorLoginType: LoginType.email,
  //        ),
  //      );
  //    } catch (e) {
  //      _sendFailureEvent(
  //        errorName: 'UnknownError',
  //        errorMessage: e.toString(),
  //        loginMethod: LoginType.email,
  //        position: position,
  //      );
  //      emit(state.copyWith(
  //        isLoading: false,
  //        errorLoginType: LoginType.email,
  //      ));
  //    }
  //  }

  Future<void> logInAnonymously(// LoginPosition position,
      ) async {
    emit(state.copyWith(isLoading: true));
    try {
      await _logInWithType(
        LoginType.anonymous,
        // position,
        () async {
          User? user = await _authenticationRepository.logInAnonymously();
          if (user != null) {
            await _upsertUserObj(user, '');
          }
        },
      );
      emit(state.copyWith(isLoading: false));
    } on LogInAnonymousFailure catch (e) {
      _sendFailureEvent(
        errorName: 'LogInAnonymousFailure',
        errorMessage: e.message,
        loginMethod: LoginType.email,
        //position: position,
        errorCode: e.code,
      );
      emit(
        state.copyWith(
          errorMessage: e.message,
          isLoading: false,
          // errorLoginType: LoginType.anonymous,
        ),
      );
    } catch (e) {
      _sendFailureEvent(
        errorName: 'UnknownError',
        errorMessage: e.toString(),
        loginMethod: LoginType.anonymous,
        // position: position,
      );
      emit(state.copyWith(
        isLoading: false,
        // errorLoginType: LoginType.anonymous,
      ));
    }
  }

  Future<void> logInWithGoogle(
    // LoginPosition position,
    Function callback, [
    bool isAnonymousUser = true,
  ]) async {
    emit(state.copyWith(isLoading: true));
    try {
      await _logInWithType(
        LoginType.gmail,
        // position,
        () async {
          User? user = await _authenticationRepository.loginInWithGoogle(isAnonymousUser);
          if (user != null) {
            await _upsertUserObj(user, user.providerData[0].providerId);
          }
        },
      );
      callback();
      emit(state.copyWith(isLoading: false));
    } on LogInWithGoogleFailure catch (e) {
      _sendFailureEvent(
        errorName: 'LogInWithGoogleFailure',
        errorMessage: e.message,
        loginMethod: LoginType.gmail,
        // position: position,
        errorCode: e.code,
      );
      showDashSnackBar(
        message: e.message,
      );
      emit(
        state.copyWith(
          errorMessage: e.message,
          isLoading: false,
          // errorLoginType: LoginType.gmail,
        ),
      );
    } on ConvertAnonymousToPermanentFailure catch (e) {
      _sendFailureEvent(
        errorName: 'ConvertAnonymousToPermanentFailure',
        errorMessage: e.message,
        loginMethod: LoginType.gmail,
        // position: position,
        errorCode: e.code,
      );
      showDashSnackBar(
        message: e.message,
      );
      emit(
        state.copyWith(
          errorMessage: e.message,
          isLoading: false,
          // errorLoginType: LoginType.gmail,
        ),
      );
    } catch (e) {
      _sendFailureEvent(
        errorName: 'UnknownError',
        errorMessage: e.toString(),
        loginMethod: LoginType.gmail,
        // position: position,
      );
      emit(state.copyWith(
        isLoading: false,
        // errorLoginType: LoginType.gmail,
      ));
    }
  }

  Future<void> logInWithFacebook(
    // LoginPosition position,
    Function callback, [
    bool isAnonymousUser = true,
  ]) async {
    emit(state.copyWith(isLoading: true));
    try {
      await _logInWithType(
        LoginType.facebook,
        // position,
        () async {
          final (User? user, String? userIdentifier) =
              await _authenticationRepository.logInWithFacebook(isAnonymousUser);
          if (user != null) {
            await _upsertUserObj(user, userIdentifier!);
          }
        },
      );
      callback();
      emit(state.copyWith(isLoading: false));
    } on LogInWithFacebookFailure catch (e) {
      _sendFailureEvent(
        errorName: 'LogInWithFacebookFailure',
        errorMessage: e.message,
        loginMethod: LoginType.facebook,
        // position: position,
        errorCode: e.code,
      );
      showDashSnackBar(
        message: e.message,
      );
      emit(
        state.copyWith(
          errorMessage: e.message,
          isLoading: false,
          // errorLoginType: LoginType.facebook,
        ),
      );
    } on ConvertAnonymousToPermanentFailure catch (e) {
      _sendFailureEvent(
        errorName: 'ConvertAnonymousToPermanentFailure',
        errorMessage: e.message,
        loginMethod: LoginType.facebook,
        // position: position,
        errorCode: e.code,
      );
      showDashSnackBar(
        message: e.message,
      );
      emit(
        state.copyWith(
          errorMessage: e.message,
          isLoading: false,
          // errorLoginType: LoginType.facebook,
        ),
      );
    } catch (e) {
      _sendFailureEvent(
        errorName: 'UnknownError',
        errorMessage: e.toString(),
        loginMethod: LoginType.facebook,
        // position: position,
      );
      emit(state.copyWith(
        isLoading: false,
        // errorLoginType: LoginType.facebook,
      ));
    }
  }

  Future<void> logInWithApple(Function callback,
      //  LoginPosition position,
      [bool isAnonymousUser = true]) async {
    emit(state.copyWith(isLoading: true));
    try {
      try {
        await _logInWithType(
          LoginType.apple,
          // position,
          () async {
            var (user, userIdentifier) = await _authenticationRepository.logInWithApple(isAnonymousUser);
            if (user != null) {
              await _upsertUserObj(user, userIdentifier!);
            }
          },
        );
      } on ConvertAnonymousToPermanentFailure {
        await _logInWithType(
          LoginType.apple,
          // position,
          () async {
            var (user, userIdentifier) = await _authenticationRepository.logInWithApple(false);
            if (user != null) {
              await _upsertUserObj(user, userIdentifier!);
            }
          },
        );
      }
      callback();
      emit(state.copyWith(isLoading: false));
    } on LogInWithAppleFailure catch (e) {
      _sendFailureEvent(
        errorName: 'LogInWithAppleFailure',
        errorMessage: e.message,
        loginMethod: LoginType.apple,
        // position: position,
        errorCode: e.code,
      );
      showDashSnackBar(
        message: e.message,
      );
      emit(
        state.copyWith(
          errorMessage: e.message,
          isLoading: false,
          // errorLoginType: LoginType.apple,
        ),
      );
    } on ConvertAnonymousToPermanentFailure catch (e) {
      _sendFailureEvent(
        errorName: 'ConvertAnonymousToPermanentFailure',
        errorMessage: e.message,
        loginMethod: LoginType.apple,
        // position: position,
        errorCode: e.code,
      );
      showDashSnackBar(
        message: e.message,
      );
      emit(
        state.copyWith(
          errorMessage: e.message,
          isLoading: false,
          // errorLoginType: LoginType.apple,
        ),
      );
    } catch (e) {
      _sendFailureEvent(
        errorName: 'UnknownError',
        errorMessage: e.toString(),
        loginMethod: LoginType.apple,
        // position: position,
      );
      emit(state.copyWith(
        isLoading: false,
        // errorLoginType: LoginType.apple,
      ));
    }
  }

  //  Future<void> sendPassResetMail() async {
  //    emit(state.copyWith(errorMessage: '', isLoading: true));
  //    try {
  //      await _authenticationRepository.sendPasswordResetEmail(state.email ?? '');
  //      emit(state.copyWith(isLoading: false, errorMessage: ''));
  //    } on PasswordResetFailure catch (e) {
  //      _sendFailureEvent(
  //        errorName: 'PasswordResetFailure',
  //        errorMessage: e.message,
  //        failureType: AnalyticsEvents.passwordResetFailure,
  //      );
  //      emit(
  //        state.copyWith(
  //          errorMessage: e.message,
  //          isLoading: false,
  //        ),
  //      );
  //    }
  //  }

  //  Future<void> confirmPasswordReset(String code) async {
  //    emit(state.copyWith(errorMessage: '', isLoading: true));
  //    try {
  //      await _authenticationRepository.confirmPasswordReset(
  //          state.password, code);
  //    } on ConfirmPasswordResetFailure catch (e) {
  //      _sendFailureEvent(
  //        errorName: 'ConfirmPasswordResetFailure',
  //        failureType: AnalyticsEvents.passwordResetFailure,
  //        errorMessage: e.message,
  //      );
  //      emit(
  //        state.copyWith(
  //          errorMessage: e.message,
  //          isLoading: false,
  //        ),
  //      );
  //    }
  //  }

  Future<void> setLoginInitiateSource(// DashBottomSheetSource loginInitiateSource,
      ) async {
    emit(state.copyWith(
        // loginInitiateSource: loginInitiateSource,
        ));
  }

  Future<void> resetBloc() async {
    emit(state.copyWith(
      errorMessage: '',
      email: '',
      userName: '',
      password: '',
      isLoading: false,
      // errorLoginType: null,
    ));
  }

  Future<void> disableUser() async {
    emit(state.copyWith(isLoading: true));
    // await UserRepository().disableUser();
    await logOut();
  }

  Future<void> logOut() async {
    AnalyticsService.instance?.sendEvent(
      AnalyticsEvent.logOut,
      {},
    );
    await _authenticationRepository.logOut();
    // await FcmRepository().deleteFcmToken(); // delete fcm token from server db
    logInAnonymously(
        // LoginPosition.settingsScreen,
        );
  }

  void _sendFailureEvent({
    required String errorName,
    AnalyticsEvent failureType = AnalyticsEvent.loginFailure,
    LoginType? loginMethod,
    // LoginPosition position = LoginPosition.bottomSheet,
    String? errorMessage,
    String? errorCode,
    String? phoneNumber,
  }) {
    final Map<String, dynamic> data = {
      AnalyticsTrackingProperties.errorMessage.name: errorMessage,
      AnalyticsTrackingProperties.errorName.name: errorName,
      AnalyticsTrackingProperties.userPhoneNumber.name: phoneNumber,
    };

    if (loginMethod != null) {}
    data[AnalyticsTrackingProperties.type.name] = loginMethod?.name;
    if (errorCode != null) {}
    data[AnalyticsTrackingProperties.errorCode.name] = errorCode;

    AnalyticsService.instance?.sendEvent(failureType, data);
  }

//  Future<ReferralCode?> getReferralCodeInfo(String referralCode) async {
//    try {
//      return await UserRepository().getReferralCodeInfo(referralCode);
//    } catch (e) {
//      if (kDebugMode) {
//        print('Error getting referral code info: $e');
//      }
//      return null;
//    }
//  }
}
