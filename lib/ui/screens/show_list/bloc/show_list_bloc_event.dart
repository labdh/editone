part of 'show_list_bloc.dart';

abstract class ShowListEvent extends Equatable {
  const ShowListEvent();

  @override
  List<Object> get props => [];
}

class ShowListFetch extends ShowListEvent {
  final String classifiers;

  const ShowListFetch(this.classifiers);
}
