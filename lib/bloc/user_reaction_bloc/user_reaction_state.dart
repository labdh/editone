part of 'user_reaction_bloc.dart';

@immutable
abstract class UserReactionState extends Equatable {
  @override
  List<Object> get props => [];
}

@immutable
class UserReactionInitialState extends UserReactionState {
  UserReactionInitialState();
}

@immutable
class UserReactionLoadingState extends UserReactionState {
  final Set<UserReactionDTO> userReactions;

  UserReactionLoadingState({required this.userReactions});

  UserReactionLoadingState copyWith({
    Set<UserReactionDTO>? userReactions,
  }) {
    return UserReactionLoadingState(
      userReactions: userReactions ?? this.userReactions,
    );
  }

  @override
  List<Object> get props => [userReactions];

  @override
  String toString() {
    return 'UserReactionLoadingState(userReactions: $userReactions)';
  }

  UserReactionLoadedState getLoadedState() {
    return UserReactionLoadedState(userReactions: userReactions);
  }
}

@immutable
class UserReactionLoadedState extends UserReactionState {
  final Set<UserReactionDTO> userReactions;

  UserReactionLoadedState({required this.userReactions});

  UserReactionLoadedState copyWith({
    Set<UserReactionDTO>? userReactions,
  }) {
    return UserReactionLoadedState(
      userReactions: userReactions ?? this.userReactions,
    );
  }

  @override
  List<Object> get props => [userReactions];

  @override
  String toString() {
    return 'UserReactionLoadedState(userReactions: $userReactions)';
  }

  UserReactionLoadingState getLoadingState(
      {Set<UserReactionDTO> reactionsToAdd = const {}, Set<UserReactionDTO> reactionsToRemove = const {}}) {
    Set<UserReactionDTO> currentReactions = userReactions;
    currentReactions.addAll(reactionsToAdd);
    currentReactions.removeWhere((element) => reactionsToRemove.contains(element));
    return UserReactionLoadingState(userReactions: currentReactions);
  }
}
