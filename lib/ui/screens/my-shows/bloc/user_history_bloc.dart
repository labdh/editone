import 'dart:math';

import 'package:bloc/bloc.dart';
import 'package:core/models/show.dart';
import 'package:core/models/show_user_history.dart';
import 'package:core/repositories/reel_history_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';

part 'user_history_event.dart';
part 'user_history_state.dart';

class UserHistoryBloc extends Bloc<UserHistoryEvent, UserHistoryState> {
  UserHistoryBloc() : super(UserHistoryInitial()) {
    on<UserHistoryLoad>(_onFetchEvent);
    on<UserHistorySet>(_onSetEvent);
  }

  void _onFetchEvent(UserHistoryLoad event, Emitter<UserHistoryState> emit) async {
    final current = state;
    late List<ShowUserHistory> history;
    if (current is UserHistoryLoading) {
      history = current.history;
    } else if (current is UserHistoryLoaded) {
      history = current.history;
    } else {
      history = [];
    }
    try {
      emit(UserHistoryLoading(history: history));
      final userHistory = await UserHistoryRepository().fetch();
      userHistory.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      emit(UserHistoryLoaded(history: userHistory));
    } catch (e) {
      emit(UserHistoryError(message: e.toString()));
    }
  }

  void _onSetEvent(UserHistorySet event, Emitter<UserHistoryState> emit) {
    final current = state;
    late List<ShowUserHistory> history;
    if (current is UserHistoryLoading) {
      history = current.history;
    } else if (current is UserHistoryLoaded) {
      history = current.history;
    } else {
      history = [];
    }
    // check if user history already exists then update the maxWatchedReelSequence
    final index = history.indexWhere((element) => element.show.id == event.show.id);
    if (index != -1) {
      history[index] = history[index]
          .copyWith(maxWatchedReelSequence: max(history[index].maxWatchedReelSequence, event.currentReelSequence));
    } else {
      history.add(ShowUserHistory(
        show: event.show,
        maxWatchedReelSequence: event.currentReelSequence,
        totalReels: event.totalReels,
        updatedAt: DateTime.now(),
      ));
    }
    emit(UserHistoryLoading(history: history));
    add(UserHistoryLoad());
  }
}
