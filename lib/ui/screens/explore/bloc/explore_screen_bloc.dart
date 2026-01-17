import 'package:core/logger.dart';
import 'package:core/models/explore_show.dart';
import 'package:core/repositories/explore_shows_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:meta/meta.dart';
import 'package:reels/bloc/base_bloc_state.dart';
import 'package:reels/ui/screens/explore/bloc/explore_bloc_cache.dart';

part 'explore_screen_event.dart';
part 'explore_screen_state.dart';

class ExploreScreenBloc extends HydratedBloc<ExploreScreenEvent, ExploreScreenState> {
  ExploreScreenBloc()
      : super(
          ExploreScreenLoadedState(
            exploreShows: (exploreCache['data'] as List<dynamic>).map((e) => ExploreShow.fromJson(e)).toList(),
          ),
        ) {
    on<ExploreScreenLoadEvent>(_onExploreScreenLoadEvent);
    on<ExploreScreenChangeActiveEvent>(_onActiveReelChangeEvent);
  }

  void _onExploreScreenLoadEvent(ExploreScreenLoadEvent event, Emitter<ExploreScreenState> emit) async {
    if (event.emitLoading) emit(ExploreScreenLoadingState());
    try {
      final exploreShows = await ExploreShowsRepository().getExploreShows();
      emit(ExploreScreenLoadedState(
        exploreShows: exploreShows,
      ));
    } catch (e) {
      emit(ExploreScreenErrorState(
        message: e.toString(),
      ));
    }
  }

  void _onActiveReelChangeEvent(ExploreScreenChangeActiveEvent event, Emitter<ExploreScreenState> emit) {
    final currState = state;
    if (currState is! ExploreScreenLoadedState) return;

    emit(
      ExploreScreenLoadedState(
        exploreShows: currState.exploreShows,
      ),
    );
  }

  @override
  ExploreScreenState? fromJson(Map<String, dynamic> json) {
    try {
      switch (json['state']) {
        case 'ExploreScreenLoadedState':
          return ExploreScreenLoadedState.fromJson(json['data']);
        case 'ExploreScreenLoadingState':
          return ExploreScreenLoadingState.fromJson(json['data']);
        case 'ExploreScreenInitialState':
          return ExploreScreenInitialState.fromJson(json['data']);
        default:
          return null;
      }
    } catch (e, st) {
      logger.e(
        'Error while de-serialising explore screen',
        error: e,
        stackTrace: st,
      );
      return ExploreScreenInitialState();
    }
  }

  @override
  Map<String, dynamic>? toJson(ExploreScreenState state) {
    return state.toJson() as Map<String, dynamic>?;
  }
}
