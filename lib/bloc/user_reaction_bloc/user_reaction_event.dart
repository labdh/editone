part of 'user_reaction_bloc.dart';

@immutable
abstract class UserReactionEvent extends Equatable {
  @override
  List<Object> get props => [];
}

@immutable
class UserReactionLoad extends UserReactionEvent {
  UserReactionLoad();
}

@immutable
class UserReactionCreateEvent extends UserReactionEvent {
  final UserReactionDTO userReaction;

  UserReactionCreateEvent({required this.userReaction});
}

@immutable
class UserReactionDeleteEvent extends UserReactionEvent {
  final UserReactionDTO userReaction;

  UserReactionDeleteEvent({required this.userReaction});
}
