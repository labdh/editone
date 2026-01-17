import 'dart:async';

import 'package:analytics/analytics.dart';
import 'package:chewie/src/center_play_button.dart';
import 'package:chewie/src/chewie_player.dart';
import 'package:chewie/src/notifiers/index.dart';
import 'package:component_library/component_library.dart';
import 'package:core/components/dash_cached_image.dart';
import 'package:dash_video_player/controller_state.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';

class ExploreScreenReelController extends StatefulWidget {
  final void Function({required bool playPressed, bool isReplay}) onPlayBackInteraction;
  final bool showPlayButton;
  final void Function({bool isHidden}) changeVisibility;
  final String? thumbnail;
  final ControllerState controllerState;

  const ExploreScreenReelController({
    required this.onPlayBackInteraction,
    required this.changeVisibility,
    required this.controllerState,
    this.showPlayButton = true,
    this.thumbnail,
    super.key,
  });

  @override
  State<StatefulWidget> createState() {
    return _ExploreScreenReelController();
  }
}

class _ExploreScreenReelController extends State<ExploreScreenReelController> with SingleTickerProviderStateMixin {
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
                  const Spacer(),
                ],
              ),
            ],
          ),
        ),
      ),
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
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!isDisposed) {
          _latestValueNotifier.value = controller.value;
        }
      });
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
                    child: CircularProgressIndicator(),
                  )
                ],
              )
            : const SizedBox();
      },
    );
  }
}
