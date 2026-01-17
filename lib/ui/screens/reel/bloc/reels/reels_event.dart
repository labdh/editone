part of 'reels_bloc.dart';

@immutable
sealed class ReelsEvent extends Equatable {
  @override
  List<Object> get props => [];
}

final class ReelsLoadEvent extends ReelsEvent {
  final String showId;
  final bool emitLoading;

  ReelsLoadEvent({
    required this.showId,
    this.emitLoading = false,
  });

  @override
  List<Object> get props => [showId, emitLoading];
}

final class ReelsChangeActiveEvent extends ReelsEvent {
  final int nextIndex;

  ReelsChangeActiveEvent({
    required this.nextIndex,
  });

  @override
  List<Object> get props => [nextIndex];
}

final class ReelUnlockEvent extends ReelsEvent {
  final String reelId;

  ReelUnlockEvent({
    required this.reelId,
  });

  @override
  List<Object> get props => [reelId];
}
