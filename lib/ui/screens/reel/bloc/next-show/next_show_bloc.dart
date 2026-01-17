import 'package:bloc/bloc.dart';
import 'package:core/models/show.dart';
import 'package:core/repositories/shows_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';

part 'next_show_event.dart';
part 'next_show_state.dart';

class NextShowBloc extends Bloc<NextShowEvent, NextShowState> {
  NextShowBloc() : super(NextShowInitial()) {
    on<NextShowLoadEvent>(_onNextShowLoadEvent);
  }

  void _onNextShowLoadEvent(NextShowLoadEvent event, Emitter<NextShowState> emit) async {
    final show = await ShowRepository().getNextShow(event.showId);
    debugPrint('NextShowBloc: show=$show');
    emit(NextShowLoaded(show: show));
  }
}
