import 'dart:math';

import 'package:analytics/models/analytics_data.dart';
import 'package:analytics/utils/event_utils.dart';
import 'package:component_library/component_library.dart';
import 'package:core/models/entity.dart';
import 'package:core/models/reel.dart';
import 'package:core/models/reel_history.dart';
import 'package:core/models/show.dart';
import 'package:core/models/show_extension.dart';
import 'package:core/models/user_reaction.dart';
import 'package:core/repositories/reel_history_repository.dart';
import 'package:dash_video_player/bloc.dart';
import 'package:dash_video_player/controller_state.dart';
import 'package:dash_video_player/dash_video_player.dart';
import 'package:dash_video_player/media_player_service.dart';
import 'package:dash_video_player/video_player_state_extension.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:reels/bloc/ads_cubit/ads_cubit.dart';
import 'package:reels/bloc/subscription_bloc/subscription_cubit.dart';
import 'package:reels/bloc/user_bloc/user_bloc.dart';
import 'package:reels/bloc/user_reaction_bloc/user_reaction_bloc.dart';
import 'package:reels/models/enums/positions.dart';
import 'package:reels/services/sharing_service.dart';
import 'package:reels/ui/components/reel_actions.dart';
import 'package:reels/ui/screens/profile/widgets/subscription/subscription_nudge_sheet.dart';
import 'package:reels/ui/screens/reel/components/reel_custom_controller.dart';
import 'package:reels/ui/screens/reel/components/reel_list.dart';
import 'package:reels/ui/screens/reel/components/unlock_widget.dart';
import 'package:reels/ui/screens/reel/reel_analytics.dart';

import 'bloc/reels/reels_bloc.dart';
import 'bloc/show/show_bloc.dart';

class ReelBody extends StatefulWidget {
  final String showId;
  final String reelId;
  final String source;
  final PageController pageController;
  final double videoStartPercentage;
  final VideoPlayerController videoPlayerController;
  final Function? onLoad;

  const ReelBody({
    required this.showId,
    required this.reelId,
    required this.source,
    required this.pageController,
    required this.videoStartPercentage,
    required this.videoPlayerController,
    this.onLoad,
    super.key,
  });

  @override
  State<ReelBody> createState() => _ReelBodyState();
}

class _ReelBodyState extends State<ReelBody> with ReelAnalytics {
  bool hidden = true;
  bool userPlayPressed = true;
  bool isPlaying = false;
  bool incremented = false;
  DateTime openTime = DateTime.now();

  DashMediaPlayerService? mediaService;
  VideoPlayerController? controller;

  AppLifecycleListener? listener;
  bool isAppInBackground = false;
  bool showingSubscriptionNudge = false;

  late final UserBloc _userBloc;
  late final ShowBloc _showBloc;
  late final ReelsBloc _reelsBloc;
  late final PreloadCubit _preloadCubit;

  bool openEventSent = false;

  @override
  void initState() {
    super.initState();
    mediaService = context.read<DashMediaPlayerService>();

    _userBloc = context.read<UserBloc>();
    _showBloc = context.read<ShowBloc>();
    _reelsBloc = context.read<ReelsBloc>();
    _preloadCubit = context.read<PreloadCubit>();
    addLifeCycleListener();
  }

  void updateProgress({required Show show, required Reel reel}) {
    UserHistoryRepository().update(
      ReelHistoryDTO(
        userId: FirebaseAuth.instance.currentUser?.uid ?? '',
        reelId: widget.reelId,
        showId: widget.showId,
        metadata: ReelHistory(
          duration: controller?.value.position.inMilliseconds.toDouble() ?? 0.0,
          progress: controller?.value.progress ?? 0,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    );

    activationAnalytics(
      show: show,
      duration: foregroundStopwatch.elapsed,
      userBloc: _userBloc,
    );
  }

  @override
  void dispose() {
    final showState = _showBloc.state;
    final reelsState = _reelsBloc.state;
    listener?.dispose();

    if (showState is! ShowLoadedState || reelsState is! ReelsLoadedState) {
      super.dispose();
      return;
    }

    final reel = reelsState.reels[reelsState.currentIndex];

    updateProgress(show: showState.show, reel: reel);

    sendReelWatchTimeEvent(
      timeSpent: foregroundStopwatch.elapsedMilliseconds,
      isBackground: false,
      show: showState.show,
      reel: reel,
    );

    sendReelWatchTimeEvent(
      timeSpent: backgroundStopwatch.elapsedMilliseconds,
      isBackground: true,
      show: showState.show,
      reel: reel,
    );
    super.dispose();
  }

  void adStateCheck({
    required AdsState adState,
    required Reel currentReel,
  }) {
    if (!mounted) return;

    if (adState.state == AdState.dismissed && currentReel.lockData.locked != true) {
      controller?.play();
      if (!incremented) {
        setState(() {
          incremented = true;
        });
        context.read<SubscriptionCubit>().incrementAdEpisodesWatched();
      }
    }

    if (adState.state == AdState.displaying) {
      controller?.pause();
    }

    if (context.read<SubscriptionCubit>().state.adEpisodesWatched == 5 && !showingSubscriptionNudge) {
      if (context.read<SubscriptionCubit>().state.products.isEmpty) {
        return;
      }
      setState(() {
        showingSubscriptionNudge = true;
      });
      showDashBottomSheet(
        context: context,
        isDismissible: false,
        child: SubscriptionNudgeSheet(
          onDismiss: () {
            if (mounted)
              setState(() {
                showingSubscriptionNudge = false;
              });
          },
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ShowBloc, ShowState>(
      builder: (context, showState) {
        return BlocBuilder<ReelsBloc, ReelsState>(
          builder: (context, reelsState) {
            if (showState is! ShowLoadedState || reelsState is! ReelsLoadedState) return Container();

            final currentReel = reelsState.reels.where((element) => element.id == widget.reelId).firstOrNull;

            if (currentReel == null) return Container();

            reel ??= currentReel;
            show ??= showState.show;

            if (!openEventSent) {
              sendOpenEvent(
                source: widget.source,
                show: showState.show,
                reel: currentReel,
              );
              openEventSent = true;
            }

            var startPercentage = 0.0;
            if (currentReel.history?.progress != null && currentReel.history!.progress > 0.0) {
              startPercentage = currentReel.history!.progress * 100;
            } else if (widget.videoStartPercentage > 0.0) {
              startPercentage = widget.videoStartPercentage;
            }

            final lastReel = reelsState.reels.map((e) => e.sequence).reduce(max);
            final isLastEp = reel?.sequence == lastReel;
            if (isLastEp && startPercentage >= reelFinishProgress) {
              startPercentage = 0;
            }

            return BlocConsumer<AdsCubit, AdsState>(
              listener: (context, adState) {
                adStateCheck(
                  adState: adState,
                  currentReel: currentReel,
                );
              },
              builder: (BuildContext context, AdsState state) {
                if (state.state == AdState.displaying) {
                  return Container();
                }

                widget.onLoad?.call();

                return DashAnalytics(
                  data: AnalyticsData(
                    id: widget.showId,
                    source: Position.reelScreen,
                    properties: getEventData(
                      show: showState.show,
                      reel: currentReel,
                    ),
                  ),
                  child: Builder(
                    builder: (context) {
                      return Stack(
                        children: [
                          DashVideoPlayer(
                            muteOnStart: false,
                            startPercentage: startPercentage.toInt(),
                            allowBackgroundPlayback: false,
                            controllerState: context.read<ControllerState>(),
                            videoPlayerController: widget.videoPlayerController,
                            overrideVideoControllerDispose: true,
                            thumbnailUrl: currentReel.thumbnailUrl,
                            subtitlesUrl: currentReel.subtitleUrl,
                            containerAspectRatio: 9 / 16,
                            autoPlay: !(context.read<AdsCubit>().state.state == AdState.displaying) &&
                                !showingSubscriptionNudge,
                            album: showState.show.name,
                            screenOpenTime: openTime,
                            title: 'Episode ${currentReel.sequence}',
                            onControllerLoad: (controller) {
                              this.controller = controller;
                              adStateCheck(
                                adState: context.read<AdsCubit>().state,
                                currentReel: currentReel,
                              );
                            },
                            onInit: onInit,
                            source: Position.reelScreen,
                            onFinish: () {
                              widget.pageController.nextPage(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                              );
                            },
                            customController: ReelCustomController(
                              controllerState: context.read<ControllerState>(),
                              onPlayBackInteraction: ({
                                required bool playPressed,
                                bool? isReplay,
                              }) {
                                sendPlaybackEvent(
                                  playing: playPressed,
                                  context: context,
                                );
                              },
                              changeVisibility: ({bool? isHidden}) {
                                setState(() {
                                  hidden = isHidden ?? false;
                                });
                              },
                              onNext: () {},
                              onPrevious: () {},
                              onCommentPressed: () {},
                              onSeek: (Duration from, Duration to) {
                                sendSeekEvent(
                                  from: from,
                                  to: to,
                                  show: showState.show,
                                  reel: currentReel,
                                );
                              },
                            ),
                            listener: (VideoPlayerValue value) {
                              if (showingSubscriptionNudge) {
                                controller?.pause();
                              }

                              playbackAnalytics(
                                value: value,
                                isAppInBackground: isAppInBackground,
                                isPlaying: isPlaying,
                                userBloc: _userBloc,
                                show: showState.show,
                                reel: currentReel,
                              );

                              bufferingAnalytics(
                                value: value,
                                show: showState.show,
                                reel: currentReel,
                              );
                            },
                          ),
                          Positioned(
                            right: 0,
                            bottom: AppSpacing.xxxl,
                            child: IgnorePointer(
                              ignoring: hidden,
                              child: AnimatedOpacity(
                                opacity: hidden ? 0.0 : 1.0,
                                duration: const Duration(milliseconds: 300),
                                child: ReelActions(
                                  pageController: widget.pageController,
                                  onLike: () {
                                    context.read<UserReactionBloc>().toggleReaction(
                                          entityId: currentReel.id,
                                          entityType: EntityType.reel,
                                          reaction: Reaction.like,
                                        );
                                  },
                                  onBookmark: () {
                                    context.read<UserReactionBloc>().toggleReaction(
                                          entityId: showState.show.id,
                                          entityType: EntityType.show,
                                          reaction: Reaction.bookmark,
                                        );
                                  },
                                  onList: () => showDashBottomSheet(
                                    title: show?.name,
                                    context: context,
                                    showCloseButton: true,
                                    child: MultiBlocProvider(
                                      providers: [
                                        BlocProvider.value(
                                          value: _showBloc,
                                        ),
                                        BlocProvider.value(
                                          value: _reelsBloc,
                                        ),
                                        BlocProvider.value(
                                          value: _preloadCubit,
                                        ),
                                      ],
                                      child: ReelList(
                                        pageController: widget.pageController,
                                      ),
                                    ),
                                  ),
                                  onShare: () {
                                    SharingService().shareShow(
                                      context: context,
                                      name: showState.show.name,
                                      description: showState.show.description,
                                      id: showState.show.id,
                                      thumbnailUrl: showState.show.thumbnail4x5 ?? '',
                                      source: Position.reelScreen.name,
                                    );
                                  },
                                  likeEntityType: EntityType.reel,
                                  likeEntityId: currentReel.id,
                                  bookmarkEntityType: EntityType.show,
                                  bookmarkEntityId: showState.show.id,
                                  likeCount: currentReel.likes,
                                  bookmarkCount: showState.show.bookmarks,
                                ),
                              ),
                            ),
                          ),
                          if (currentReel.lockData.locked) ...[
                            Positioned(
                              left: 0,
                              right: 0,
                              top: 0,
                              bottom: 0,
                              child: Stack(
                                children: [
                                  BlurContainer(
                                    child: LayoutBuilder(
                                      builder: (context, constraints) {
                                        return SizedBox(
                                          width: constraints.maxWidth,
                                          height: constraints.maxHeight,
                                        );
                                      },
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 0,
                                    left: 0,
                                    right: 0,
                                    child: UnlockWidget(
                                      reel: currentReel,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          ]
                        ],
                      );
                    },
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  //TODO: Fix this later
  void addLifeCycleListener() {
    if (listener != null) {
      return;
    }

    listener = AppLifecycleListener(
      onPause: () {
        // if (Platform.isIOS && userPlayPressed) {
        //   mediaService?.play();
        // }

        isAppInBackground = true;
        // send time spent in foreground

        sendReelWatchTimeEvent(
          timeSpent: foregroundStopwatch.elapsedMilliseconds,
          isBackground: false,
          show: show!,
          reel: reel!,
        );

        foregroundStopwatch.stop();
        foregroundStopwatch.reset();
        backgroundStopwatch.reset();

        if (isPlaying) {
          backgroundStopwatch.start();
        }

        updateProgress(
          show: show!,
          reel: reel!,
        );
      },
      onResume: () {
        isAppInBackground = false;
        // send time spent in background

        sendReelWatchTimeEvent(
          timeSpent: backgroundStopwatch.elapsedMilliseconds,
          isBackground: true,
          show: show!,
          reel: reel!,
        );

        backgroundStopwatch.stop();
        backgroundStopwatch.reset();
        foregroundStopwatch.reset();

        if (isPlaying) {
          foregroundStopwatch.start();
        }
      },
    );
  }
}
