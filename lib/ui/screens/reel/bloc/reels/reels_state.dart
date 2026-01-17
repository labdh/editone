part of 'reels_bloc.dart';

@immutable
sealed class ReelsState extends Equatable {
  final String showId;

  const ReelsState({
    required this.showId,
  });
}

final class ReelsInitialState extends ReelsState {
  ReelsInitialState({required super.showId});

  @override
  List<Object?> get props => [];
}

final class ReelsLoadingState extends ReelsState {
  ReelsLoadingState({required super.showId});

  @override
  List<Object?> get props => [showId];
}

final class ReelsLoadedState extends ReelsState {
  final List<Reel> reels;
  final int currentIndex;

  ReelsLoadedState({
    required this.reels,
    required this.currentIndex,
    required super.showId,
  });

  @override
  List<Object?> get props => [reels.length, currentIndex, showId];
}

final class ReelsUnlockedState extends ReelsLoadedState {
  ReelsUnlockedState({
    required super.reels,
    required super.currentIndex,
    required super.showId,
  });

  @override
  List<Object?> get props => [reels, currentIndex, showId];
}

final class ReelsErrorState extends ReelsState {
  final String message;

  ReelsErrorState({
    required this.message,
    required super.showId,
  });

  @override
  List<Object?> get props => [message, showId];
}
