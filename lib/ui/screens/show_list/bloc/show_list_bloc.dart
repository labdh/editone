import 'package:core/core.dart';
import 'package:core/models/show.dart';
import 'package:core/repositories/shows_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'show_list_bloc_event.dart';
part 'show_list_bloc_state.dart';

class ShowListBloc extends Bloc<ShowListEvent, ShowListState> {
  ShowListBloc() : super(ShowListInitial()) {
    on<ShowListFetch>(_onShowListFetch);
  }

  void _onShowListFetch(ShowListFetch event, Emitter<ShowListState> emit) async {
    emit(ShowListLoading(event.classifiers));
    try {
      final shows = await ShowRepository().getShowByClassifier(classifiers: event.classifiers);
      emit(ShowListLoaded(shows, event.classifiers));
    } catch (e) {
      logger.e(e.toString());
      emit(ShowListError(e.toString()));
    }
  }
}
