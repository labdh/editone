import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

part 'app_event.dart';
part 'app_state.dart';

class AppBloc extends Bloc<AppEvent, AppState> {
  AppBloc(AppInitialState super.state) {
    on<AppErrorEvent>(_onAppError);
  }

  _onAppError(AppErrorEvent event, Emitter<AppState> emit) {
    emit(
      AppErrorState(
        message: event.message,
      ),
    );
  }
}
