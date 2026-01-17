import 'dart:async';

import 'package:authentication/authentication.dart';
import 'package:core/models/requests/user_update_request.dart';
import 'package:core/repositories/user_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'auth_event.dart';
part 'auth_state.dart';

//TODO: Implement user requests
//TODO: Create anon users in backend
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  bool reloaded = false;

  AuthBloc({required AuthenticationRepository authenticationRepository})
      : _authenticationRepository = authenticationRepository,
        super(authenticationRepository.currentUser != null
            ? AuthLoadedState(AuthenticationStatus.authenticated, authenticationRepository.currentUser!)
            : AuthInitialState(AuthenticationStatus.unauthenticated)) {
    on<AuthUserChanged>(_onUserChanged);
    on<AuthUserVerification>(_onAppUserVerification);
    _userSubscription = FirebaseAuth.instance.userChanges().listen(
          (User? user) {},
        );
    _userSubscription.onData((data) {
      if (data != null) {
        add(AuthUserChanged(data));
      }
    });
  }

  final AuthenticationRepository _authenticationRepository;
  late final StreamSubscription<User?> _userSubscription;

  void _onAppUserVerification(AuthUserVerification event, Emitter<AuthState> emit) {
    debugPrint('AuthUserVerification $_authenticationRepository');
    // send event to track the number of times user has initiated email verification
    // _authenticationRepository
    //     .sendEmailVerification()
    //     .whenComplete(() => showDashSnackBar(
    //   message: 'Check your mail for verification link',
    //   icon: SnackBarIcon.info,
    // ))
    //     .onError((error, stackTrace) {
    //   if (error is EmailVerificationFailure) {
    //     showDashSnackBar(
    //       message: error.message,
    //       icon: SnackBarIcon.error,
    //     );
    //   }
    // });
  }

  Future<void> _onUserChanged(AuthUserChanged event, Emitter<AuthState> emit) async {
    User? currentUser;
    if (state is AuthLoadedState) {
      currentUser = (state as AuthLoadedState).user;
    }

    if (event.user != currentUser) {
      UserRepository().update(UserUpdateRequest(
        timezoneOffset: DateTime.now().timeZoneOffset.inMilliseconds,
      ));
    }

    emit(AuthLoadedState(AuthenticationStatus.authenticated, event.user,
        userChanged: currentUser?.uid != event.user.uid));

    // final currentUserState = await UserRepository().checkUserState();
    // if (currentUserState == UserState.disabled) {
    //   await enableUserAndShowToast();
    // }
  }

  // Future<void> enableUserAndShowToast() async {
  //   await UserRepository().enableUser();
  //   showDashSnackBar(
  //     message: 'Account reactivated successfully',
  //     icon: SnackBarIcon.info,
  //   );
  // }
  //
  @override
  Future<void> close() {
    // _userSubscription.cancel();
    return super.close();
  }
}
