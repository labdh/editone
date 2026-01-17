part of 'auth_bloc.dart';

enum AuthenticationStatus {
  authenticated,
  unauthenticated,
}

@immutable
sealed class AuthState extends Equatable {
  @override
  List<Object> get props => [];
}

@immutable
class AuthInitialState extends AuthState {
  AuthInitialState(this.authenticationStatus);

  final AuthenticationStatus authenticationStatus;

  @override
  List<Object> get props => [authenticationStatus];
}

@immutable
class AuthLoadedState extends AuthState {
  AuthLoadedState(this.authenticationStatus, this.user, {this.userChanged = false});

  final AuthenticationStatus authenticationStatus;
  final User user;
  final bool userChanged;

  @override
  List<Object> get props => [authenticationStatus, user.uid, userChanged];

  AuthLoadedState copyWith({
    AuthenticationStatus? authenticationStatus,
    User? user,
    bool? userChanged,
  }) {
    return AuthLoadedState(
      authenticationStatus ?? this.authenticationStatus,
      user ?? this.user,
      userChanged: userChanged ?? this.userChanged,
    );
  }
}
