part of 'user_bloc.dart';

sealed class UserEvent extends Equatable {
  const UserEvent();
}

class UserLoadEvent extends UserEvent {
  const UserLoadEvent();

  @override
  List<Object> get props => [];
}

class UserPropertiesUpdateEvent extends UserEvent {
  final List<TypedUserProperty> properties;

  const UserPropertiesUpdateEvent({required this.properties});

  @override
  List<Object> get props => [properties];
}
