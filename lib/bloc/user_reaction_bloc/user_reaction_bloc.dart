import 'package:bloc/bloc.dart';
import 'package:core/core.dart';
import 'package:core/models/entity.dart';
import 'package:core/models/user_reaction.dart';
import 'package:core/repositories/user_reaction_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';

part 'user_reaction_event.dart';
part 'user_reaction_state.dart';

class UserReactionBloc extends Bloc<UserReactionEvent, UserReactionState> {
  UserReactionBloc() : super(UserReactionInitialState()) {
    on<UserReactionLoad>(_onUserReactionLoadEvent);
    on<UserReactionCreateEvent>(_onUserReactionCreateEvent);
    on<UserReactionDeleteEvent>(_onUserReactionDeleteEvent);
  }

  void _onUserReactionLoadEvent(UserReactionLoad event, Emitter<UserReactionState> emit) async {
    try {
      Set<UserReactionDTO> currentReactions = {};
      final currState = state;
      if (currState is UserReactionLoadedState) {
        currentReactions = currState.userReactions;
      } else if (currState is UserReactionLoadingState) {
        currentReactions = currState.userReactions;
      }
      emit(UserReactionLoadingState(userReactions: currentReactions));
      List<UserReactionDTO> userReactions = await UserReactionRepository().fetchAll();
      emit(UserReactionLoadedState(userReactions: userReactions.toSet()));
    } catch (e) {
      logger.e('Error loading user reactions: $e');
    }
  }

  void _onUserReactionCreateEvent(UserReactionCreateEvent event, Emitter<UserReactionState> emit) async {
    try {
      final currState = state;
      UserReactionDTO userReaction = event.userReaction;
      if (currState is UserReactionLoadedState) {
        emit(currState.getLoadingState(reactionsToAdd: {userReaction}));
      } else if (currState is UserReactionLoadingState) {
        emit(currState.copyWith(userReactions: currState.userReactions..add(userReaction)));
      }
      await UserReactionRepository().insert(userReaction);
      Set<UserReactionDTO> currentReactions = {};
      if (currState is UserReactionLoadingState) {
        currentReactions = currState.userReactions;
      } else if (currState is UserReactionLoadedState) {
        currentReactions = currState.userReactions;
      }
      currentReactions.add(userReaction);
      emit(UserReactionLoadedState(userReactions: currentReactions));

      if (event.userReaction.reaction == Reaction.bookmark) {
        //TODO: Add toast
      }
    } catch (e) {
      logger.e('Error creating user reaction: $e');
    }
  }

  void _onUserReactionDeleteEvent(UserReactionDeleteEvent event, Emitter<UserReactionState> emit) async {
    try {
      final currState = state;
      UserReactionDTO userReaction = event.userReaction;
      if (currState is UserReactionLoadedState) {
        emit(currState.getLoadingState(reactionsToRemove: {userReaction}));
      } else if (currState is UserReactionLoadingState) {
        emit(currState.copyWith(
            userReactions: currState.userReactions.where((element) => element != userReaction).toSet()));
      }
      await UserReactionRepository().delete(userReaction);
      Set<UserReactionDTO> currentReactions = {};
      if (currState is UserReactionLoadingState) {
        currentReactions = currState.userReactions;
      } else if (currState is UserReactionLoadedState) {
        currentReactions = currState.userReactions;
      }
      currentReactions.remove(userReaction);
      emit(UserReactionLoadedState(userReactions: currentReactions));
      if (event.userReaction.reaction == Reaction.bookmark) {
        //TODO: Add toast
      }
    } catch (e) {
      logger.e('Error deleting user reaction: $e');
    }
  }

  bool isReacted({
    required String entityId,
    required EntityType entityType,
    Reaction reaction = Reaction.like,
  }) {
    final currState = state;
    if (currState is UserReactionLoadedState) {
      return currState.userReactions.any(
        (element) => element.entityId == entityId && element.entityType == entityType && element.reaction == reaction,
      );
    } else if (currState is UserReactionLoadingState) {
      return currState.userReactions.any(
        (element) => element.entityId == entityId && element.entityType == entityType && element.reaction == reaction,
      );
    }
    return false;
  }

  void toggleReaction({
    required String entityId,
    required EntityType entityType,
    required Reaction reaction,
  }) {
    if (isReacted(entityId: entityId, entityType: entityType, reaction: reaction)) {
      add(
        UserReactionDeleteEvent(
          userReaction: UserReactionDTO(
            entityType: entityType,
            entityId: entityId,
            reaction: reaction,
          ),
        ),
      );
    } else {
      add(
        UserReactionCreateEvent(
          userReaction: UserReactionDTO(
            entityType: entityType,
            entityId: entityId,
            reaction: reaction,
          ),
        ),
      );
    }
  }
}
