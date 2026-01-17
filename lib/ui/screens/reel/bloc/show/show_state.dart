part of 'show_bloc.dart';

sealed class ShowState extends Equatable {
  final String showId;

  const ShowState({required this.showId});
}

final class ShowInitialState extends ShowState {
  ShowInitialState({required super.showId});

  @override
  List<Object> get props => [showId];
}

final class ShowLoadingState extends ShowState {
  ShowLoadingState({
    required super.showId,
  });

  @override
  List<Object> get props => [showId];
}

final class ShowLoadedState extends ShowState {
  final Show show;

  ShowLoadedState({
    required this.show,
    required super.showId,
  });

  @override
  List<Object> get props => [show, showId];
}

final class ShowErrorState extends ShowState {
  final String message;

  ShowErrorState({
    required this.message,
    required super.showId,
  });

  @override
  List<Object> get props => [
        message,
        showId,
      ];
}
