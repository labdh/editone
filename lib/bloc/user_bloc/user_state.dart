part of 'user_bloc.dart';

sealed class UserState extends Equatable {
  const UserState();
}

final class UserInitialState extends UserState {
  @override
  List<Object> get props => [];
}

final class UserLoadedState extends UserState {
  final List<TypedUserProperty> properties;

  const UserLoadedState({required this.properties});

  @override
  List<Object> get props => [properties];
}

final class UserLoadingState extends UserState {
  const UserLoadingState();

  @override
  List<Object> get props => [];
}
