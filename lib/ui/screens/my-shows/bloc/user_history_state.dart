part of 'user_history_bloc.dart';

abstract class UserHistoryState extends Equatable {
  const UserHistoryState();

  @override
  List<Object> get props => [];
}

@immutable
class UserHistoryInitial extends UserHistoryState {}

@immutable
class UserHistoryLoading extends UserHistoryState {
  final List<ShowUserHistory> history;

  UserHistoryLoading({required this.history});
}

@immutable
class UserHistoryError extends UserHistoryState {
  final String message;

  UserHistoryError({required this.message});
}

@immutable
class UserHistoryLoaded extends UserHistoryState {
  final List<ShowUserHistory> history;

  UserHistoryLoaded({required this.history});

  @override
  List<Object> get props => [history.length];
}
