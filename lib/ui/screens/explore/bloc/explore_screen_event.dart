part of 'explore_screen_bloc.dart';

@immutable
sealed class ExploreScreenEvent extends Equatable {}

final class ExploreScreenLoadEvent extends ExploreScreenEvent {
  final String showId;
  final bool emitLoading;

  ExploreScreenLoadEvent({
    required this.showId,
    this.emitLoading = false,
  });

  @override
  List<Object> get props => [showId, emitLoading];
}

final class ExploreScreenChangeActiveEvent extends ExploreScreenEvent {
  final int nextIndex;

  ExploreScreenChangeActiveEvent({
    required this.nextIndex,
  });

  @override
  List<Object> get props => [nextIndex];
}
