import 'dart:async';

import 'package:analytics/analytics.dart';
import 'package:chewie/src/center_play_button.dart';
import 'package:chewie/src/chewie_player.dart';
import 'package:chewie/src/chewie_progress_colors.dart';
import 'package:chewie/src/helpers/utils.dart';
import 'package:chewie/src/notifiers/index.dart';
import 'package:component_library/component_library.dart';
import 'package:core/components/dash_cached_image.dart';
import 'package:dash_video_player/controller_state.dart';
import 'package:dash_video_player/dash_video_progress_bar.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:reels/ui/screens/reel/bloc/reels/reels_bloc.dart';
import 'package:reels/ui/screens/reel/bloc/show/show_bloc.dart';
import 'package:video_player/video_player.dart';

class ReelCustomController extends StatefulWidget {
  final void Function({required bool playPressed, bool isReplay}) onPlayBackInteraction;
  final bool showPlayButton;
  final void Function({bool isHidden}) changeVisibility;
  final Function onNext;
  final Function onPrevious;
  final Function onCommentPressed;
  final void Function(Duration from, Duration to) onSeek;
  final String? thumbnail;
  final ControllerState controllerState;

  const ReelCustomController({
    required this.onPlayBackInteraction,
    required this.changeVisibility,
    required this.onNext,
    required this.onPrevious,
    required this.onCommentPressed,
    required this.controllerState,
    required this.onSeek,
    this.showPlayButton = true,
    this.thumbnail,
    super.key,
  });

  @override
  State<StatefulWidget> createState() {
    return _CustomReelControlsState();
  }
}

class _CustomReelControlsState extends State<ReelCustomController> with SingleTickerProviderStateMixin {
  late PlayerNotifier notifier;
  late ValueNotifier<VideoPlayerValue> _latestValueNotifier;

  Timer? _hideTimer;
  final marginSize = 5.0;
  Timer? _expandCollapseTimer;
  Timer? _initTimer;
  Timer? _bufferingDisplayTimer;
  final ValueNotifier<bool> _displayBufferingNotifier = ValueNotifier<bool>(false);
  bool isDisposed = false;

  late VideoPlayerController controller;
  bool _initialThumbnailShown = false;

  // We know that _chewieController is set in didChangeDependencies
  ChewieController get chewieController => _chewieController!;
  ChewieController? _chewieController;

  @override
  void initState() {
    super.initState();
    notifier = Provider.of<PlayerNotifier>(context, listen: false);
    final duration = _chewieController?.videoPlayerController.value.duration ?? Duration.zero;
    _latestValueNotifier = ValueNotifier<VideoPlayerValue>(VideoPlayerValue(duration: duration));
  }

  void showControls() {
    setNotifierValue(value: false);
  }

  @override
  Widget build(BuildContext context) {
    if (_latestValueNotifier.value.hasError) {
      return chewieController.errorBuilder != null
          ? chewieController.errorBuilder!(
              context,
              chewieController.videoPlayerController.value.errorDescription!,
            )
          : const Center(
              child: Icon(
                CupertinoIcons.exclamationmark_circle,
                color: Colors.white,
                size: 42,
              ),
            );
    }

    return BlocBuilder<ShowBloc, ShowState>(
      builder: (context, state) {
        return BlocBuilder<ReelsBloc, ReelsState>(
          builder: (context, state) {
            return MouseRegion(
              onHover: (_) => _cancelAndRestartTimer(),
              child: GestureDetector(
                onTap: () => _cancelAndRestartTimer(),
                child: AbsorbPointer(
                  absorbing: notifier.hideStuff,
                  child: Stack(
                    children: [
                      _buildBufferingIndicator(),
                      _buildHitArea(),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          _buildTopBar(),
                          const Spacer(),
                          _buildBottomBar(),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    isDisposed = true;
    _dispose();
    super.dispose();
  }

  void _showControlsListener() {
    if (controller.value.isCompleted && !controller.value.isPlaying) {
      showControls();
    }
  }

  void _dispose() {
    controller.removeListener(_updateState);
    controller.removeListener(_showControlsListener);
    _hideTimer?.cancel();
    _expandCollapseTimer?.cancel();
    _initTimer?.cancel();
  }

  @override
  void didChangeDependencies() {
    final oldController = _chewieController;
    _chewieController = ChewieController.of(context);
    controller = chewieController.videoPlayerController;

    if (oldController != chewieController) {
      _dispose();
      _initialize();
    }

    super.didChangeDependencies();
  }

  Widget _buildBottomBar() {
    return AnimatedOpacity(
      opacity: notifier.hideStuff ? 0.0 : 1.0,
      duration: const Duration(milliseconds: 300),
      child: Container(
        decoration: BoxDecoration(
          color: AppColor.baseBlack,
        ),
        child: Container(
          alignment: Alignment.bottomCenter,
          padding: const EdgeInsets.all(
            AppSpacing.s,
          ),
          decoration: const BoxDecoration(
            color: Colors.transparent,
          ),
          child: SizedBox(
            height: 56,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: <Widget>[
                _buildProgressBar(),
                const SizedBox(width: AppSpacing.s),
                _buildFooter(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void setNotifierValue({required bool value}) {
    if (isDisposed) return;
    setState(() {
      notifier.hideStuff = value;
      widget.changeVisibility(isHidden: value);
    });
  }

  Widget _buildHitArea() {
    return ValueListenableBuilder(
      valueListenable: _displayBufferingNotifier,
      builder: (context, isBuffering, child) {
        if (isBuffering) {
          return const SizedBox();
        }
        return ValueListenableBuilder(
          valueListenable: _latestValueNotifier,
          builder: (context, value, child) {
            final bool isFinished = _latestValueNotifier.value.isCompleted;
            final bool showPlayButton = !notifier.hideStuff;

            return DashTouchable(
              onTap: () {
                if (_latestValueNotifier.value.isPlaying) {
                  if (notifier.hideStuff == false) {
                    setNotifierValue(value: true);
                  } else {
                    _cancelAndRestartTimer();
                  }
                } else {
                  _hideTimer?.cancel();
                  setNotifierValue(value: false);
                  _playPause();
                }
              },
              name: AnalyticsEvent.reelPlayback,
              data: {
                AnalyticsTrackingProperties.isPlaying.name: controller.value.isPlaying ? false : true,
              },
              child: CenterPlayButton(
                backgroundColor: AppColor.baseBlack.withOpacity(0.5),
                iconColor: AppColor.baseWhite,
                isFinished: isFinished,
                isPlaying: controller.value.isPlaying,
                show: showPlayButton,
                onPressed: _playPause,
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFooter() {
    return ValueListenableBuilder(
      valueListenable: _latestValueNotifier,
      builder: (BuildContext context, value, Widget? child) {
        final position = value.position;
        final duration = value.duration;
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SizedBox(
              width: 90,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    child: Text(
                      formatDuration(position),
                      style: AppText.body2.copyWith(
                        fontFamily: 'Roboto Mono',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  SizedBox(
                    child: Text(
                      '/',
                      style: AppText.body2.copyWith(
                        fontFamily: 'Roboto Mono',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Container(
                    alignment: Alignment.centerRight,
                    child: Text(
                      formatDuration(duration),
                      style: AppText.body2.copyWith(
                        fontFamily: 'Roboto Mono',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                // SubtitleSwitch(
                //   onTap: () {
                //     _cancelAndRestartTimer();
                //   },
                // ),
                // CustomVideoAction(
                //   name: AnalyticsEvent.quality,
                //   onTap: () {
                //     _cancelAndRestartTimer();
                //   },
                //   label: 'Auto',
                //   minLabelWidth: 10,
                //   svg: 'assets/svg/quality-outline.svg',
                // ),
                PlaybackSpeed(
                  onTap: () {
                    _cancelAndRestartTimer();
                  },
                  chewieController: chewieController,
                ),
                // CustomVideoAction(
                //   name: AnalyticsEvent.pip,
                //   onTap: () {
                //     _cancelAndRestartTimer();
                //   },
                //   svg: 'assets/svg/pip-outline.svg',
                // ),
              ],
            )
          ],
        );
      },
    );
  }

  Widget _buildTopBar() {
    return BlocBuilder<ShowBloc, ShowState>(builder: (context, showState) {
      return BlocBuilder<ReelsBloc, ReelsState>(builder: (context, reelsState) {
        final show = showState is ShowLoadedState ? showState.show : null;
        final reel = reelsState is ReelsLoadedState ? reelsState.reels[reelsState.currentIndex] : null;

        return AnimatedOpacity(
          opacity: notifier.hideStuff ? 0.0 : 1.0,
          duration: const Duration(milliseconds: 300),
          child: SizedBox(
            width: MediaQuery.sizeOf(context).width,
            child: Container(
              margin: const EdgeInsets.only(
                top: AppSpacing.xxs,
              ),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    width: 30,
                    height: 22,
                    child: DashBackButton(
                      onTap: () {
                        context.pop();
                      },
                      padding: const EdgeInsets.only(
                        right: AppSpacing.s,
                        left: AppSpacing.xs,
                      ),
                    ),
                  ),
                  Flexible(
                    child: Text(
                      '${show?.name} (S${reel?.season} E${reel?.sequence})',
                      style: AppText.heading3,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                  Container()
                ],
              ),
            ),
          ),
        );
      });
    });
  }

  void _cancelAndRestartTimer() {
    _hideTimer?.cancel();

    setNotifierValue(value: false);
    _startHideTimer();
  }

  Future<void> _initialize() async {
    controller.addListener(_updateState);
    controller.addListener(_showControlsListener);
    _updateState();

    if (controller.value.isPlaying || chewieController.autoPlay) {
      _startHideTimer();
    }

    if (chewieController.showControlsOnInitialize) {
      _initTimer = Timer(const Duration(milliseconds: 200), () {
        setNotifierValue(value: false);
        Future.delayed(const Duration(seconds: 3), () {
          setNotifierValue(value: true);
        });
      });
    }
  }

  Widget _buildProgressBar() {
    return Expanded(
      child: DashVideoProgressBar(
        controller,
        barHeight: 5,
        handleHeight: 0,
        drawShadow: true,
        colors: chewieController.cupertinoProgressColors ??
            ChewieProgressColors(
              playedColor: AppColor.primary,
              handleColor: const Color.fromARGB(
                255,
                255,
                255,
                255,
              ),
              bufferedColor: const Color.fromARGB(
                60,
                255,
                255,
                255,
              ),
              backgroundColor: const Color.fromARGB(
                20,
                255,
                255,
                255,
              ),
            ),
        onDragStart: () async {
          _hideTimer?.cancel();
        },
        onDragUpdate: () async {
          _hideTimer?.cancel();
        },
        onDragEnd: () async {
          _startHideTimer();
        },
        onSeek: widget.onSeek,
      ),
    );
  }

  void _playPause() {
    final isFinished = _latestValueNotifier.value.position >= _latestValueNotifier.value.duration;
    setState(() {
      if (controller.value.isPlaying) {
        setNotifierValue(value: false);
        _hideTimer?.cancel();
        controller.pause();
        widget.onPlayBackInteraction(playPressed: false);
      } else {
        setNotifierValue(value: true);

        if (!controller.value.isInitialized) {
          controller.initialize().then((_) {
            controller.play();
          });
        } else {
          if (isFinished) {
            controller.seekTo(Duration.zero);
            widget.onPlayBackInteraction(playPressed: true, isReplay: true);
          } else {
            widget.onPlayBackInteraction(playPressed: true);
          }
          controller.play();
        }
      }
    });
  }

  void _startHideTimer() {
    final hideControlsTimer = chewieController.hideControlsTimer.isNegative
        ? ChewieController.defaultHideControlsTimer
        : chewieController.hideControlsTimer;
    _hideTimer = Timer(hideControlsTimer, () {
      setNotifierValue(value: true);
    });
  }

  void _bufferingTimerTimeout() {
    _displayBufferingNotifier.value = true;
    if (mounted) {
      setState(() {});
    }
  }

  void _updateState() {
    if (!mounted) return;

    // display the progress bar indicator only after the buffering delay if it has been set
    if (chewieController.progressIndicatorDelay != null) {
      if (controller.value.isBuffering) {
        _bufferingDisplayTimer ??= Timer(
          chewieController.progressIndicatorDelay!,
          _bufferingTimerTimeout,
        );
      } else {
        _bufferingDisplayTimer?.cancel();
        _bufferingDisplayTimer = null;
        _displayBufferingNotifier.value = false;
      }
    } else {
      if (_latestValueNotifier.value.duration.inSeconds > 0) {
        _displayBufferingNotifier.value = controller.value.isBuffering;
      } else {
        _displayBufferingNotifier.value = true;
      }
    }
    if (!_latestValueNotifier.value.isInitialized && controller.value.isInitialized) {
      _latestValueNotifier.value = controller.value;
      setState(() {});
    } else {
      _latestValueNotifier.value = chewieController.videoPlayerController.value;
    }
  }

  Widget _buildBufferingIndicator() {
    return ValueListenableBuilder(
      valueListenable: _displayBufferingNotifier,
      builder: (context, value, child) {
        if (!_initialThumbnailShown && controller.value.isPlaying) {
          Future.delayed(const Duration(milliseconds: 500), () {
            if (!isDisposed) {
              _initialThumbnailShown = true;
            }
          });
        }
        final hasThumbnail = widget.thumbnail != null;
        final thumbnailURL = widget.thumbnail ?? '';
        return value
            ? Stack(
                children: [
                  if (!_initialThumbnailShown && hasThumbnail)
                    DashCachedImage(
                      imageUrl: thumbnailURL,
                      fit: BoxFit.cover,
                    ),
                  const Center(
                    child: CupertinoActivityIndicator(),
                  )
                ],
              )
            : const SizedBox();
      },
    );
  }
}

class CustomVideoAction extends StatelessWidget {
  final String svg;
  final AnalyticsEvent name;
  final Map<String, dynamic>? data;
  final Function onTap;
  final String? label;
  final double minLabelWidth;

  const CustomVideoAction({
    super.key,
    required this.svg,
    required this.name,
    required this.onTap,
    this.data,
    this.label,
    this.minLabelWidth = 40.0,
  });

  @override
  Widget build(BuildContext context) {
    return DashTouchable(
      name: name,
      data: data,
      onTap: () => onTap(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        child: Row(
          children: [
            SvgPicture.asset(
              svg,
              width: 24,
              height: 24,
            ),
            if (label != null)
              Padding(
                padding: const EdgeInsets.only(
                  left: AppSpacing.xxs,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: minLabelWidth,
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      label!,
                      style: AppText.body2.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class PlaybackSpeed extends StatelessWidget {
  final ChewieController chewieController;
  final Function onTap;

  const PlaybackSpeed({
    super.key,
    required this.onTap,
    required this.chewieController,
  });

  @override
  Widget build(BuildContext context) {
    final currentSpeed = chewieController.videoPlayerController.value.playbackSpeed;
    final speeds = chewieController.playbackSpeeds;
    final nextSpeed = speeds.firstWhere(
      (element) => element > currentSpeed,
      orElse: () => speeds.first,
    );

    return CustomVideoAction(
      onTap: () {
        onTap();
        chewieController.videoPlayerController.setPlaybackSpeed(nextSpeed);
      },
      data: {
        AnalyticsTrackingProperties.nextSpeed.name: nextSpeed,
      },
      name: AnalyticsEvent.speedChange,
      svg: 'assets/svg/speedometer-outline.svg',
      label: '${currentSpeed}x',
    );
  }
}

class SubtitleSwitch extends StatelessWidget {
  final Function onTap;

  const SubtitleSwitch({
    super.key,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final controllerState = context.watch<ControllerState>();

    return CustomVideoAction(
        onTap: () {
          onTap();
          controllerState.updateState(
            ccEnabled: !controllerState.ccEnabled,
          );
        },
        name: AnalyticsEvent.subtitles,
        svg: controllerState.ccEnabled ? 'assets/svg/cc-filled.svg' : 'assets/svg/cc-outline.svg');
  }
}
