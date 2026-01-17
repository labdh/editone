import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:video_player/video_player.dart';

class DashMediaPlayerService extends BaseAudioHandler with QueueHandler, SeekHandler {
  bool mediaItemAdded = false;
  VideoPlayerController? videoController;

  String? videoUrl;
  String? thumbnail;
  String? title;
  String? album;
  String? id;
  Function? onPlay;
  Function? onPause;
  void Function({Duration from, Duration to})? onSeek;
  Function? onNext;
  Function? onPrevious;
  bool autoPlay = false;

  @override
  Future<void> play() async {
    onPlay?.call();
    await videoController?.play();
  }

  @override
  Future<void> pause() async {
    onPause?.call();
    await videoController?.pause();
  }

  @override
  Future<void> stop() async {
    await videoController?.pause();
    await videoController?.seekTo(Duration.zero);
    unawaited(mediaItem.drain());
    unawaited(playbackState.drain());
    return super.stop();
  }

  @override
  Future<void> seek(Duration position) async {
    if (videoController == null) return;
    final currPos = videoController!.value.position;
    await videoController!.seekTo(position);
    onSeek?.call(from: currPos, to: position);
  }

  Future<void> setVolume(double volume) async {
    await videoController?.setVolume(volume);
  }

  Future<void> update({
    required String videoUrl,
    required String thumbnail,
    required String title,
    required String id,
    required VideoPlayerController videoPlayerController,
    String? album,
    bool autoPlay = true,
    Function? onMiniPlayerPlay,
    Function? onMiniPlayerPause,
    void Function({Duration from, Duration to})? onMiniPlayerSeek,
    Function? onMiniPlayerNext,
    Function? onMiniPlayerPrevious,
  }) async {
    this.videoUrl = videoUrl;
    this.thumbnail = thumbnail;
    this.title = title;
    this.album = album;
    this.id = id;
    this.autoPlay = autoPlay;
    this.onPlay = onMiniPlayerPlay;
    this.onPause = onMiniPlayerPause;
    this.onSeek = onMiniPlayerSeek;
    this.onNext = onMiniPlayerNext;
    this.onPrevious = onMiniPlayerPrevious;

    videoController = videoPlayerController;
    videoController?.addListener(broadcastState);
  }

  void broadcastState() {
    if (videoController == null) return;

    if (!mediaItemAdded && (videoController?.value.duration ?? Duration.zero) > Duration.zero) {
      mediaItemAdded = true;
      mediaItem.add(
        MediaItem(
          // TODO(a): Change Placeholders
          id: id ?? 'Dashtoon',
          album: album ?? 'Dashtoon',
          title: title ?? 'Dashtoon',
          artUri: Uri.parse(thumbnail ?? ''),
          duration: videoController?.value.duration ?? Duration.zero,
        ),
      );
    }

    playbackState.add(
      playbackState.value.copyWith(
        controls: [
          MediaControl.rewind,
          MediaControl(
            androidIcon:
                playbackState.value.playing ? 'drawable/audio_service_pause' : 'drawable/audio_service_play_arrow',
            label: playbackState.value.playing ? 'Pause' : 'Play',
            action: MediaAction.playPause,
          ),
          MediaControl.fastForward,
        ],
        systemActions: const {
          MediaAction.seek,
        },
        androidCompactActionIndices: const [0, 1, 2],
        processingState:
            (videoController?.value.isInitialized ?? false) ? AudioProcessingState.ready : AudioProcessingState.idle,
        playing: videoController?.value.isPlaying ?? false,
        updatePosition: videoController?.value.position ?? Duration.zero,
        speed: videoController?.value.playbackSpeed ?? 1,
      ),
    );
  }

  void dispose() {
    mediaItemAdded = false;
  }

  Duration? get position => videoController?.value.position;
}
