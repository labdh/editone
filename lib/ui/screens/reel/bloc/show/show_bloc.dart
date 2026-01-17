import 'package:bloc/bloc.dart';
import 'package:core/logger.dart';
import 'package:core/models/show.dart';
import 'package:core/repositories/shows_repository.dart';
import 'package:equatable/equatable.dart';

part 'show_event.dart';
part 'show_state.dart';

class ShowBloc extends Bloc<ShowEvent, ShowState> {
  ShowBloc() : super(ShowInitialState(showId: '')) {
    on<ShowLoadEvent>(_onShowLoadEvent);
  }

  void _onShowLoadEvent(ShowLoadEvent event, Emitter<ShowState> emit) async {
    if (event.emitLoading)
      emit(ShowLoadingState(
        showId: event.id,
      ));
    try {
      final show = await ShowRepository().getById(id: event.id);
      emit(ShowLoadedState(
        show: show,
        showId: show.id,
      ));
    } catch (e) {
      logger.e('Error loading show', error: e);
      emit(ShowErrorState(
        message: e.toString(),
        showId: event.id,
      ));
    }
  }
}
