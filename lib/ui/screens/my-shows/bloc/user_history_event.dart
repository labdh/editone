part of 'user_history_bloc.dart';

abstract class UserHistoryEvent extends Equatable {
  const UserHistoryEvent();

  @override
  List<Object> get props => [];
}

@immutable
class UserHistoryLoad extends UserHistoryEvent {
  const UserHistoryLoad();
}

@immutable
class UserHistorySet extends UserHistoryEvent {
  final Show show;
  final int currentReelSequence;
  final int totalReels;

  const UserHistorySet({
    required this.show,
    required this.currentReelSequence,
    required this.totalReels,
  });

  @override
  List<Object> get props => [show, currentReelSequence, totalReels];
}
