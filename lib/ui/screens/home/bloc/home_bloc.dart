import 'package:analytics/services/performance_tracer.dart';
import 'package:core/logger.dart';
import 'package:core/models/layout.dart';
import 'package:core/repositories/layout_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:reels/bloc/base_bloc_state.dart';
import 'package:reels/ui/screens/home/bloc/home_bloc_cache.dart';

part 'home_bloc_event.dart';
part 'home_bloc_state.dart';

class HomeBloc extends HydratedBloc<HomeBlocEvent, HomeBlocState> {
  HomeBloc() : super(HomeBlocLoaded(layout: Layout.fromJson(homeCache['data']))) {
    on<HomeLoadEvent>(_onLoad);
  }

  void _onLoad(HomeLoadEvent event, Emitter<HomeBlocState> emit) async {
    PerformanceTracer.instance?.log(PerformanceEventType.homeLoadDuration);
    if (state is! HomeBlocLoaded) {
      emit(HomeBlocLoading());
    }
    final layout = await LayoutRepository.getLayout();
    PerformanceTracer.instance?.log(PerformanceEventType.homeLoadDuration);
    emit(HomeBlocLoaded(layout: layout));
  }

  @override
  HomeBlocState? fromJson(Map<String, dynamic> json) {
    try {
      switch (json['state']) {
        case 'HomeBlocLoaded':
          return HomeBlocLoaded.fromJson(json['data']);
        case 'HomeBlocLoading':
          return HomeBlocLoading.fromJson(json['data']);
        case 'HomeBlocInitial':
          return HomeBlocInitial.fromJson(json['data']);
        default:
          return null;
      }
    } catch (e, st) {
      logger.e('Error while de-serialising homepage', error: e, stackTrace: st);
      return HomeBlocInitial();
    }
  }

  @override
  Map<String, dynamic>? toJson(HomeBlocState state) {
    return state.toJson() as Map<String, dynamic>?;
  }
}
