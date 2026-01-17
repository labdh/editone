part of 'show_list_bloc.dart';

abstract class ShowListState extends Equatable {
  const ShowListState();

  @override
  List<Object> get props => [];
}

class ShowListInitial extends ShowListState {
  const ShowListInitial();
}

class ShowListLoading extends ShowListState {
  final String classifiers;

  const ShowListLoading(this.classifiers);
}

class ShowListLoaded extends ShowListState {
  final List<Show> shows;
  final String classifiers;

  const ShowListLoaded(this.shows, this.classifiers);

  @override
  List<Object> get props => [shows];
}

class ShowListError extends ShowListState {
  final String message;

  const ShowListError(this.message);

  @override
  List<Object> get props => [message];
}
