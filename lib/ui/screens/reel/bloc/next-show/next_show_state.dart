part of 'next_show_bloc.dart';

abstract class NextShowState extends Equatable {
  const NextShowState();

  @override
  List<Object> get props => [];
}

class NextShowInitial extends NextShowState {}

class NextShowLoaded extends NextShowState {
  final Show show;

  NextShowLoaded({
    required this.show,
  });

  @override
  List<Object> get props => [show];
}
