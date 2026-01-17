import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:video_player/video_player.dart';

part 'preload_state.dart';

class PreloadCubit extends Cubit<PreloadState> {
  PreloadCubit(super.initialState);

  Future<void> _initializeControllerAtIndex(int index) async {
    if (state.urls.length > index && index >= 0) {
      final VideoPlayerController _controller = VideoPlayerController.networkUrl(
        Uri.parse(state.urls[index]),
        videoPlayerOptions: VideoPlayerOptions(
          allowBackgroundPlayback: state.allowBackgroundPlayback,
        ),
      );

      final newControllers = Map<int, VideoPlayerController>.from(state.controllers);
      newControllers[index] = _controller;

      emit(state.copyWith(controllers: newControllers));

      await _controller.initialize();
    }
  }

  Future<void> _playControllerAtIndex(int index) async {
    if (state.urls.length > index && index >= 0) {
      state.controllers[index]?.play();
    }
  }

  Future<void> _stopControllerAtIndex(int index) async {
    if (state.urls.length > index && index >= 0) {
      state.controllers[index]?.pause();
    }
  }

  Future<void> _disposeControllerAtIndex(int index) async {
    if (state.urls.length > index && index >= 0) {
      final VideoPlayerController? _controller = state.controllers[index];
      _controller?.dispose();

      if (_controller != null) {
        final existingControllers = Map<int, VideoPlayerController>.from(state.controllers);
        existingControllers.remove(_controller);
        emit(state.copyWith(controllers: existingControllers));
      }
    }
  }

  Future<void> setFetchCallBack(List<String> Function(int) fetchCallBack) async {
    emit(state.copyWith(fetchCallback: fetchCallBack));
  }

  Future<void> fetch(int index) async {
    if (!isClosed) emit(state.copyWith(isLoading: true));

    final List<String> urls = await state.fetchCallback(index);

    if (!isClosed) emit(state.copyWith(urls: state.urls + urls));

    await _initializeControllerAtIndex(index);

    _playControllerAtIndex(index);

    if (!isClosed) emit(state.copyWith(isLoading: false));

    await _initializeControllerAtIndex(index + 1);

    if (!isClosed) emit(state.copyWith(reloadCounter: state.reloadCounter + 1));
  }

  Future<void> pauseAnyPlayingController({int? skipIndex}) async {
    state.controllers.forEach((index, controller) async {
      if (skipIndex != null && index == skipIndex) {
        return;
      } else {
        await controller.pause();
      }
    });
  }

  Future<void> setLoading() async {
    emit(state.copyWith(isLoading: true));
  }

  // Future<void> getVideos(SendPort preloadSendPort) async {
  //   ReceivePort isolateReceivePort = ReceivePort();
  //
  //   preloadSendPort.send(isolateReceivePort.sendPort);
  //
  //   await for (var message in isolateReceivePort) {
  //     if (message is List) {
  //       final int index = message[0] as int;
  //
  //       final SendPort isolateResponseSendPort = message[1] as SendPort;
  //
  //       final List<String> _urls =
  //     }
  //   }
  // }
  //
  // Future<void> _createIsolate(int index) async {
  //   ReceivePort preloadReceivePort = ReceivePort();
  //
  //   Isolate.spawn<SendPort>(entryPoint, message)
  // }

  void _playNext(int index) {
    _stopControllerAtIndex(index - 1);
    _disposeControllerAtIndex(index - 2);
    _playControllerAtIndex(index);
    _initializeControllerAtIndex(index + 1);
    pauseAnyPlayingController(skipIndex: index);
  }

  void _playPrevious(int index) {
    _stopControllerAtIndex(index + 1);
    _disposeControllerAtIndex(index + 2);
    _playControllerAtIndex(index);
    _initializeControllerAtIndex(index - 1);
    pauseAnyPlayingController(skipIndex: index);
  }

  Future<void> videoIndexChanged(int index) async {
    emit(state.copyWith(isLoading: true));

    if (state.controllers[index] == null) {
      _initializeControllerAtIndex(index);
    }

    pauseAnyPlayingController();

    if (index > state.focusedIndex) {
      _playNext(index);
    } else {
      _playPrevious(index);
    }

    emit(state.copyWith(focusedIndex: index, isLoading: false));
  }

  Future<void> disposeCurrent() async {
    state.controllers.forEach((index, controller) async {
      await controller.pause();
      await controller.dispose();
    });
    emit(state.copyWith(
      controllers: {},
      urls: [],
    ));
  }

  Future<void> initializeController(int index) async {
    if (state.controllers.length > index && index >= 0) {
      if (state.controllers[index] != null && !state.controllers[index]!.value.isInitialized) {
        try {
          await state.controllers[index]!.initialize();
          emit(state.copyWith(reloadCounter: state.reloadCounter + 1));
        } catch (error) {
          if (error is StateError && error.message.contains("Future already completed")) {
            emit(state.copyWith(reloadCounter: state.reloadCounter + 1));
          } else {
            throw error;
          }
        }
      } else {
        emit(state.copyWith(reloadCounter: state.reloadCounter + 1));
      }
    } else {
      emit(state.copyWith(reloadCounter: state.reloadCounter + 1));
    }
  }
}
