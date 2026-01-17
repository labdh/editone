part of 'next_show_bloc.dart';

abstract class NextShowEvent extends Equatable {
  const NextShowEvent();

  @override
  List<Object> get props => [];
}

class NextShowLoadEvent extends NextShowEvent {
  final String showId;

  NextShowLoadEvent({
    required this.showId,
  });

  @override
  List<Object> get props => [showId];
}
