import 'package:chewie/chewie.dart';
import 'package:component_library/component_library.dart';
import 'package:core/logger.dart';
import 'package:core/models/base_enum.dart';
import 'package:dash_video_player/controller_state.dart';
import 'package:dash_video_player/enums.dart';
import 'package:dash_video_player/media_player_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:subtitle/subtitle.dart' as subtitle;
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';

class DashVideoPlayer extends StatefulWidget {
  final String? url;
  final ControllerState? controllerState;

  final void Function({bool playPressed, PlaybackSource source})? onPlaybackInteraction;
  final void Function({bool mutePressed, PlaybackSource source})? onVolumeInteraction;
  final void Function({Duration from, Duration to, PlaybackSource source})? onSeek;
  final void Function({PlaybackSource source})? onNext;
  final void Function({PlaybackSource source})? onPrevious;

  final void Function({String url, Object? error, StackTrace? stackTrace})? onVideoLoadError;
  final void Function(VideoPlayerValue)? listener;
  final void Function(VideoPlayerController)? onControllerLoad;
  final void Function({required Duration duration, required DateTime screenOpenTime})? onInit;

  final VoidCallback? onFinish;

  final Widget? customController;
  final double? containerHeight;
  final double containerAspectRatio;
  final double? videoAspectRatio;
  final bool muteOnStart;
  final bool showControlsOnInitialize;
  final bool autoPlay;
  final bool autoInitialize;
  final bool looping;
  final bool allowMuting;
  final bool showControls;
  final bool allowFullScreen;
  final List<double> playbackSpeeds;
  final bool allowPlaybackSpeedChanging;
  final bool showOptions;
  final bool draggableProgressBar;
  final bool pauseOnScroll;
  final String? thumbnailUrl;
  final String? backgroundPlaybackThumbnailUrl;
  final bool showThumbnailWhenInitializing;
  final int? startPercentage;
  final double borderRadius;
  final VideoPlayerController? videoPlayerController;
  final bool showPlayButtonOverThumbnail;
  final bool enableWakelock;
  final Widget? thumbnailWidget;
  final BoxFit? fit;
  final double? containerWidth;
  final bool allowBackgroundPlayback;
  final String? album;
  final String? title;
  final String? subtitlesUrl;
  final BaseEnum source;
  final bool overrideVideoControllerDispose;
  final DateTime screenOpenTime;

  const DashVideoPlayer({
    this.url,
    required this.containerAspectRatio,
    required this.source,
    required this.screenOpenTime,
    this.onVideoLoadError,
    super.key,
    this.controllerState,
    this.onPlaybackInteraction,
    this.onVolumeInteraction,
    this.containerHeight,
    this.autoPlay = false,
    this.autoInitialize = false,
    this.muteOnStart = true,
    this.allowMuting = true,
    this.showControls = true,
    this.showControlsOnInitialize = false,
    this.looping = false,
    this.allowFullScreen = false,
    this.allowPlaybackSpeedChanging = false,
    this.playbackSpeeds = const [0.75, 1, 1.25],
    this.showOptions = false,
    this.draggableProgressBar = true,
    this.pauseOnScroll = true,
    this.customController,
    this.thumbnailUrl,
    this.startPercentage,
    this.onFinish,
    this.showThumbnailWhenInitializing = false,
    this.borderRadius = AppBorder.m,
    this.videoPlayerController,
    this.showPlayButtonOverThumbnail = false,
    this.thumbnailWidget,
    this.fit,
    this.containerWidth,
    this.videoAspectRatio,
    this.enableWakelock = false,
    this.allowBackgroundPlayback = false,
    this.album,
    this.title,
    this.onNext,
    this.onPrevious,
    this.onSeek,
    this.backgroundPlaybackThumbnailUrl,
    this.listener,
    this.subtitlesUrl,
    this.onControllerLoad,
    this.overrideVideoControllerDispose = true,
    this.onInit,
  })  : assert(
          fit == null ||
              (fit == BoxFit.fitHeight && containerHeight != null) ||
              (fit == BoxFit.fitWidth && containerWidth != null),
          'containerHeight or containerWidth must be provided when fit is provided',
        ),
        assert(
          videoPlayerController != null || url != null,
          'Either URL or video player controller must be provided',
        );

  @override
  State<DashVideoPlayer> createState() => _DashVideoPlayerState();
}

class _DashVideoPlayerState extends State<DashVideoPlayer> {
  late final ChewieController _chewieController;
  late final VideoPlayerController _videoPlayerController;
  subtitle.SubtitleController? _subtitleController;
  Duration? startDuration;
  bool isFinished = false;
  bool hasInitialized = false;
  DashMediaPlayerService? audioHandler;
  DateTime lastDebounce = DateTime.now();
  DateTime initTime = DateTime.now();
  subtitle.Subtitle? currSubtitle;

  void setCurrentSubtitle() {
    if (_subtitleController?.initialized != true || _subtitleController?.subtitles.isEmpty == true) {
      return;
    }

    setState(() {
      currSubtitle = _subtitleController!.durationSearch(_videoPlayerController.value.position);
    });
  }

  void debounceListener() {
    if (!mounted) return;
    final now = DateTime.now();
    if (now.difference(lastDebounce).inMilliseconds < 500 && _videoPlayerController.value.isPlaying) return;
    lastDebounce = now;

    setCurrentSubtitle();
  }

  @override
  void initState() {
    super.initState();
    audioHandler = context.read<DashMediaPlayerService>();
    _handleVideoPlayerInitiation();

    if (widget.subtitlesUrl != null && widget.subtitlesUrl!.isNotEmpty) {
      _subtitleController = subtitle.SubtitleController(
        provider: subtitle.SubtitleProvider.fromNetwork(Uri.parse(widget.subtitlesUrl!)),
      );

      _subtitleController?.initial();
    } else {
      _subtitleController = null;
    }

    _chewieController = ChewieController(
      videoPlayerController: _videoPlayerController,
      showControlsOnInitialize: widget.showControlsOnInitialize,
      autoPlay: widget.autoPlay,
      autoInitialize: widget.autoInitialize,
      allowedScreenSleep: !widget.enableWakelock,
      looping: widget.looping,
      allowMuting: widget.allowMuting,
      showControls: widget.showControls,
      allowFullScreen: widget.allowFullScreen,
      playbackSpeeds: widget.playbackSpeeds,
      allowPlaybackSpeedChanging: widget.allowPlaybackSpeedChanging,
      aspectRatio: widget.videoAspectRatio ?? widget.containerAspectRatio,
      showOptions: widget.showOptions,
      draggableProgressBar: widget.draggableProgressBar,
      customControls: widget.customController,
    );
    _videoPlayerController.addListener(_initializationListener);
    _videoPlayerController.addListener(_handleOnFinish);
  }

  void _handleOnFinish() {
    if (!mounted) return;
    if (_videoPlayerController.value.duration.inSeconds == 0) return;
    if (_videoPlayerController.value.position.inMilliseconds >=
            _videoPlayerController.value.duration.inMilliseconds - 50 &&
        !isFinished) {
      isFinished = true;
      widget.onFinish?.call();
    } else if (_videoPlayerController.value.position.inMilliseconds <
        _videoPlayerController.value.duration.inMilliseconds - 50) {
      isFinished = false;
    }
  }

  void _handleVideoPlayerInitiation() {
    if (widget.videoPlayerController != null) {
      _videoPlayerController = widget.videoPlayerController!;
    } else {
      _videoPlayerController = VideoPlayerController.networkUrl(
        Uri.parse(widget.url!),
        videoPlayerOptions: VideoPlayerOptions(
          allowBackgroundPlayback: widget.allowBackgroundPlayback,
        ),
      );
      if (!widget.autoPlay && !widget.autoInitialize && !_videoPlayerController.value.isInitialized) {
        _videoPlayerController.initialize().then((_) {
          if (mounted) return;
          // get duration of video
          if (widget.startPercentage == null) return;
          final startSecond = _videoPlayerController.value.duration.inSeconds * widget.startPercentage! / 100;
          startDuration = Duration(seconds: startSecond.toInt());
          _videoPlayerController.seekTo(startDuration!);
        }, onError: (Object error, StackTrace stackTrace) {
          widget.onVideoLoadError?.call(
            url: widget.url ?? widget.videoPlayerController?.dataSource ?? "",
            error: error,
            stackTrace: stackTrace,
          );
          logger.e(
            'Error initializing video player',
            error: error,
            stackTrace: stackTrace,
          );
        });
      }
    }

    _videoPlayerController.addListener(debounceListener);
    if (widget.muteOnStart) {
      _videoPlayerController.setVolume(0);
    } else {
      _videoPlayerController.setVolume(1);
    }

    if (widget.listener != null) {
      _videoPlayerController.addListener(() {
        widget.listener?.call(_videoPlayerController.value);
      });
    }

    widget.onControllerLoad?.call(_videoPlayerController);

    if (widget.allowBackgroundPlayback) {
      audioHandler?.update(
        videoUrl: widget.url ?? widget.videoPlayerController!.dataSource,
        thumbnail: widget.backgroundPlaybackThumbnailUrl ?? widget.thumbnailUrl ?? '',
        title: widget.title ?? 'Dashtoon',
        album: widget.album ?? 'Dashtoon',
        id: widget.url ?? widget.videoPlayerController!.dataSource,
        videoPlayerController: _videoPlayerController,
        onMiniPlayerPlay: () => widget.onPlaybackInteraction?.call(
          playPressed: true,
          source: PlaybackSource.miniPlayer,
        ),
        onMiniPlayerSeek: ({Duration? from, Duration? to}) {
          widget.onSeek?.call(
            from: from ?? Duration.zero,
            to: to ?? Duration.zero,
            source: PlaybackSource.miniPlayer,
          );
        },
        onMiniPlayerPause: () => widget.onPlaybackInteraction?.call(
          playPressed: false,
          source: PlaybackSource.miniPlayer,
        ),
        onMiniPlayerNext: () => widget.onNext?.call(source: PlaybackSource.miniPlayer),
        onMiniPlayerPrevious: () => widget.onPrevious?.call(source: PlaybackSource.miniPlayer),
      );
    }
  }

  void _initializationListener() {
    if (hasInitialized || !_videoPlayerController.value.isInitialized) return;
    hasInitialized = true;

    if (widget.startPercentage != null && mounted) {
      final startSecond = _videoPlayerController.value.duration.inSeconds * widget.startPercentage! / 100;
      startDuration = Duration(seconds: startSecond.toInt());
      _videoPlayerController.seekTo(startDuration!);
    }

    widget.onInit?.call(duration: DateTime.now().difference(initTime), screenOpenTime: widget.screenOpenTime);
  }

  @override
  void dispose() {
    audioHandler?.dispose();

    _videoPlayerController.removeListener(_initializationListener);

    if (!widget.overrideVideoControllerDispose) {
      _videoPlayerController.dispose();
    } else {
      _videoPlayerController.pause();
    }

    _chewieController.dispose();

    super.dispose();
  }

  void _pause() {
    if (!mounted) return;
    _videoPlayerController.pause();
  }

  void _play() {
    if (!mounted) return;
    _videoPlayerController.play();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Semantics(
          label: 'Video Player',
          child: Container(
            width: MediaQuery.sizeOf(context).width,
            height: widget.containerHeight,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.borderRadius),
            ),
            clipBehavior: Clip.hardEdge,
            child: Builder(builder: (context) {
              return VisibilityDetector(
                key: Key('${widget.source.name} ${widget.url}'),
                onVisibilityChanged: (VisibilityInfo info) {
                  if (!mounted) return;

                  if (info.visibleFraction == 0 && !widget.pauseOnScroll) {
                    _pause();
                  } else if (info.visibleFraction < 0.5 && widget.pauseOnScroll) {
                    _pause();
                  } else {
                    if (!_videoPlayerController.value.isPlaying) {
                      _play();
                    }
                  }
                },
                child: _Player(
                  chewieController: _chewieController,
                  showPlayButtonOverThumbnail: widget.showPlayButtonOverThumbnail,
                  containerAspectRatio: widget.containerAspectRatio,
                  videoAspectRatio: widget.videoAspectRatio,
                  fit: widget.fit,
                  containerHeight: widget.containerHeight,
                  containerWidth: widget.containerWidth,
                ),
              );
            }),
          ),
        ),
        if (widget.controllerState?.ccEnabled == true)
          Positioned(
            //TODO: Fix this,
            bottom: 100,
            left: 0,
            right: 0,
            child: Center(
              child: Stack(
                children: [
                  Text(
                    currSubtitle?.data ?? '',
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    style: AppText.heading2.copyWith(
                        fontWeight: FontWeight.w500,
                        foreground: Paint()
                          ..style = PaintingStyle.stroke
                          ..strokeWidth = 3
                          ..color = AppColor.baseBlack),
                  ),
                  Text(
                    currSubtitle?.data ?? '',
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    style: AppText.heading2.copyWith(
                      color: AppColor.baseWhite,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Player extends StatelessWidget {
  const _Player({
    required ChewieController chewieController,
    required this.showPlayButtonOverThumbnail,
    required this.containerAspectRatio,
    this.videoAspectRatio,
    this.fit,
    this.containerHeight,
    this.containerWidth,
  })  : _chewieController = chewieController,
        assert(
          fit == null ||
              (fit == BoxFit.fitHeight && containerHeight != null) ||
              (fit == BoxFit.fitWidth && containerWidth != null),
          'containerHeight or containerWidth must be provided when fit is provided',
        );

  final ChewieController _chewieController;
  final bool showPlayButtonOverThumbnail;
  final double containerAspectRatio;
  final double? videoAspectRatio;
  final BoxFit? fit;
  final double? containerWidth;
  final double? containerHeight;

  @override
  Widget build(BuildContext context) {
    if (fit == null) {
      return Chewie(
        controller: _chewieController,
      );
    }

    double boxFitHeight = 0;
    double boxFitWidth = 0;
    if (fit == BoxFit.fitHeight) {
      boxFitHeight = containerHeight!;
      boxFitWidth = boxFitHeight * videoAspectRatio!;
    } else if (fit == BoxFit.fitWidth) {
      boxFitWidth = containerWidth!;
      boxFitHeight = boxFitWidth / videoAspectRatio!;
    }

    return ClipRect(
      child: SizedBox(
        width: boxFitWidth,
        height: boxFitHeight,
        child: FittedBox(
          fit: fit!,
          child: SizedBox(
            width: boxFitWidth,
            height: boxFitHeight,
            child: Chewie(
                key: Key(_chewieController.videoPlayerController.dataSource.toString()), controller: _chewieController),
          ),
        ),
      ),
    );
  }
}
