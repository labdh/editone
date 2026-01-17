import 'package:bloc/bloc.dart';
import 'package:core/models/reel.dart';
import 'package:core/repositories/reels_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

part 'reels_event.dart';
part 'reels_state.dart';

class ReelsBloc extends Bloc<ReelsEvent, ReelsState> {
  ReelsBloc() : super(ReelsInitialState(showId: '')) {
    on<ReelsLoadEvent>(_onReelsLoadEvent);
    on<ReelsChangeActiveEvent>(_onActiveReelChangeEvent);
    on<ReelUnlockEvent>(_onReelUnlockEvent);
  }

  void _onReelsLoadEvent(ReelsLoadEvent event, Emitter<ReelsState> emit) async {
    if (event.emitLoading)
      emit(ReelsLoadingState(
        showId: event.showId,
      ));
    try {
      final reels = await ReelsRepository().getByShowId(id: event.showId);
      reels.sort((a, b) => a.sequence.compareTo(b.sequence));
      int currentIndex = 0;
      if (state is ReelsLoadedState) {
        currentIndex = (state as ReelsLoadedState).currentIndex;
      }
      emit(ReelsLoadedState(
        reels: reels,
        currentIndex: currentIndex,
        showId: event.showId,
      ));
    } catch (e) {
      emit(ReelsErrorState(
        message: e.toString(),
        showId: event.showId,
      ));
    }
  }

  void _onActiveReelChangeEvent(
    ReelsChangeActiveEvent event,
    Emitter<ReelsState> emit,
  ) {
    final currState = state;
    if (currState is! ReelsLoadedState) return;

    emit(
      ReelsLoadedState(
        showId: currState.showId,
        reels: currState.reels,
        currentIndex: event.nextIndex,
      ),
    );
    // add(ReelsLoadEvent(showId: currState.showId));
  }

  void _onReelUnlockEvent(ReelUnlockEvent event, Emitter<ReelsState> emit) {
    final currState = state;
    if (currState is! ReelsLoadedState) return;

    final reels = currState.reels.map((reel) {
      if (reel.id == event.reelId) {
        return reel.copyWith(
          lockData: reel.lockData.copyWith(locked: false),
        );
      }
      return reel;
    }).toList();

    emit(
      ReelsUnlockedState(
        showId: currState.showId,
        reels: reels,
        currentIndex: currState.currentIndex,
      ),
    );
  }
}
