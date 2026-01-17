import 'package:analytics/analytics.dart';
import 'package:analytics/models/analytics_data.dart';
import 'package:analytics/services/analytics_service.dart';
import 'package:component_library/component_library.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:core/models/base_enum.dart';
import 'package:core/models/entity.dart';
import 'package:core/models/explore_show.dart';
import 'package:core/models/user_reaction.dart';
import 'package:core/services/shared_preference_service.dart';
import 'package:dash_video_player/bloc.dart';
import 'package:dash_video_player/controller_state.dart';
import 'package:dash_video_player/dash_video_player.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:reels/bloc/user_reaction_bloc/user_reaction_bloc.dart';
import 'package:reels/config/constants/router_query_params.dart';
import 'package:reels/models/enums/positions.dart';
import 'package:reels/services/sharing_service.dart';
import 'package:reels/ui/base/base_page.dart';
import 'package:reels/ui/components/expandable_read_more_text.dart';
import 'package:reels/ui/components/reel_actions.dart';
import 'package:reels/ui/screens/explore/bloc/explore_screen_bloc.dart';
import 'package:reels/ui/screens/explore/components/explore_screen_reel_controller.dart';
import 'package:reels/ui/screens/explore/components/swipe_tooltip.dart';
import 'package:reels/ui/screens/reel/bloc/reels/reels_bloc.dart';
import 'package:reels/ui/screens/reel/bloc/show/show_bloc.dart';

class ExploreScreen extends BasePage {
  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends BaseState<ExploreScreen> with SingleTickerProviderStateMixin, BasicPage {
  final PageController pageController = PageController(initialPage: 0);

  bool showingToolTip = false;

  @override
  void initState() {
    super.initState();
    _handleSwipeToolTip();
  }

  void _handleSwipeToolTip() {
    final sp = GetIt.I<SharedPreferenceService>();
    final toolTipAlreadyShown = sp.getBool(SharedPreferenceKey.exploreSwipeToolTipShown, defaultValue: false);
    if (toolTipAlreadyShown) return;
    sp.setBool(SharedPreferenceKey.exploreSwipeToolTipShown, true);
    Future.delayed(Duration(seconds: 1), () {
      if (mounted) {
        showToolTip();
        // create animation of scrolling page by some offset
        _handleSwipeUpAnimation();
      }
    });
  }

  void _handleSwipeUpAnimation() {
    if (!pageController.hasClients) {
      Future.delayed(Duration(milliseconds: 100), () {
        _handleSwipeUpAnimation();
      });
      return;
    }
    pageController.animateTo(
      100,
      duration: Duration(seconds: 1),
      curve: Curves.easeInOut,
    );
  }

  void showToolTip() {
    setState(() {
      showingToolTip = true;
    });
  }

  void dismissToolTip() {
    setState(() {
      showingToolTip = false;
    });
  }

  @override
  Widget pageBody() {
    return ChangeNotifierProvider(
      create: (context) => ControllerState(
        ccEnabled: false,
      ),
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ExploreScreenBloc>(
            create: (context) => ExploreScreenBloc(),
          ),
        ],
        child: BlocBuilder<ExploreScreenBloc, ExploreScreenState>(
          builder: (BuildContext context, ExploreScreenState state) {
            if (state is ExploreScreenLoadingState || state is ExploreScreenInitialState) {
              final exploreBloc = context.read<ExploreScreenBloc>();
              exploreBloc.add(ExploreScreenLoadEvent(showId: 'showId', emitLoading: true));
              return Center(
                child: CupertinoActivityIndicator(),
              );
            } else if (state is ExploreScreenErrorState) {
              return Center(
                child: Text(state.message),
              );
            }

            final screenState = state as ExploreScreenLoadedState;

            List<String> handleVideoLoad(int index) {
              final exploreScreenState = context.read<ExploreScreenBloc>().state;
              if (exploreScreenState is ExploreScreenLoadedState) {
                return exploreScreenState.exploreShows.map((shows) => shows.reelUrl).toList();
              }
              return List.empty();
            }

            return BlocProvider(
              lazy: false,
              create: (context) => PreloadCubit(
                PreloadState(
                  fetchCallback: handleVideoLoad,
                ),
              ),
              child: BlocBuilder<PreloadCubit, PreloadState>(
                builder: (BuildContext context, PreloadState preloadState) {
                  if (preloadState.controllers.isEmpty && !preloadState.isLoading) {
                    context.read<PreloadCubit>().fetch(0);
                  }

                  if (preloadState.isLoading) {
                    return Container(
                      color: AppColor.baseBlack,
                      child: Center(
                        child: CupertinoActivityIndicator(),
                      ),
                    );
                  }

                  return Stack(
                    children: [
                      PageView.builder(
                        controller: pageController,
                        scrollDirection: Axis.vertical,
                        onPageChanged: (index) {
                          context.read<PreloadCubit>().videoIndexChanged(index);
                        },
                        itemBuilder: (BuildContext context, int index) {
                          return DashAnalytics(
                            data: AnalyticsData(
                              source: Position.exploreScreen,
                              id: screenState.exploreShows[index].showId,
                              entityType: EntityType.show,
                              yPos: index,
                              screenName: screenName().name,
                              properties: {
                                AnalyticsTrackingProperties.showName.name: screenState.exploreShows[index].showName,
                                AnalyticsTrackingProperties.reelId.name: screenState.exploreShows[index].reelId,
                                AnalyticsTrackingProperties.sequence.name: screenState.exploreShows[index].sequence,
                              },
                            ),
                            child: preloadState.controllers[index] != null
                                ? Builder(
                                    builder: (context) {
                                      if (!preloadState.controllers.containsKey(index) ||
                                          !preloadState.controllers[index]!.value.isInitialized) {
                                        return Center(child: CupertinoActivityIndicator());
                                      }

                                      screenLoaded();
                                      return ExploreScreenReel(
                                        exploreShow: screenState.exploreShows[index],
                                        pageController: pageController,
                                        videoController: preloadState.controllers[index]!,
                                      );
                                    },
                                  )
                                : Container(),
                          );
                        },
                        itemCount: screenState.exploreShows.length,
                      ),
                      AnimatedOpacity(
                        opacity: showingToolTip ? 1 : 0,
                        duration: Duration(milliseconds: 500),
                        child: Listener(
                          behavior: HitTestBehavior.translucent,
                          onPointerDown: (PointerDownEvent event) => dismissToolTip(),
                          child: SwipeToolTip(
                            dismissTooltip: dismissToolTip,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  BaseEnum screenName() {
    return Position.exploreScreen;
  }
}

class ExploreScreenReel extends StatefulWidget {
  final PageController pageController;
  final VideoPlayerController videoController;

  const ExploreScreenReel({
    super.key,
    required this.videoController,
    required this.exploreShow,
    required this.pageController,
  });

  final ExploreShow exploreShow;

  @override
  State<ExploreScreenReel> createState() => _ExploreScreenReelState();
}

class _ExploreScreenReelState extends State<ExploreScreenReel> {
  int _debounceTimeStamp = 0;
  double _currentVideoPercentage = 0.0;
  DateTime openTime = DateTime.now();

  late PreloadCubit _preloadCubit;

  void debounce(Function func) {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now - _debounceTimeStamp > 500) {
      _debounceTimeStamp = now;
      func();
    }
  }

  @override
  void initState() {
    _preloadCubit = BlocProvider.of<PreloadCubit>(context);
    context.read<ShowBloc>().add(ShowLoadEvent(id: widget.exploreShow.showId));
    Future.delayed(Duration(seconds: 5), () {
      if (!mounted) return;

      context.read<ReelsBloc>().add(ReelsLoadEvent(showId: widget.exploreShow.showId));
    });
    super.initState();
  }

  @override
  void dispose() {
    _preloadCubit.pauseAnyPlayingController();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          alignment: Alignment.bottomCenter,
          clipBehavior: Clip.hardEdge,
          decoration: BoxDecoration(
            color: AppColor.baseBlack,
          ),
          child: DashVideoPlayer(
            screenOpenTime: openTime,
            muteOnStart: false,
            allowBackgroundPlayback: false,
            borderRadius: 0,
            videoPlayerController: widget.videoController,
            overrideVideoControllerDispose: true,
            thumbnailUrl: widget.exploreShow.thumbnailUrl,
            containerHeight: MediaQuery.sizeOf(context).width * 16 / 9,
            controllerState: context.read<ControllerState>(),
            looping: false,
            subtitlesUrl: widget.exploreShow.subtitleUrl,
            containerAspectRatio: 9 / 16,
            autoPlay: true,
            source: Position.exploreScreen,
            onFinish: () {
              final nextReelId = widget.exploreShow.nextReelId;
              if (nextReelId != null) {
                context.pushNamed('reel', pathParameters: {
                  'id': widget.exploreShow.showId,
                }, queryParameters: {
                  RouteQueryParams.nextReelId.name: nextReelId,
                });
              }
            },
            listener: (value) {
              debounce(() {
                final currentPosition = value.position;
                final videoDuration = value.duration;
                final currentPercentage = currentPosition.inSeconds / videoDuration.inSeconds * 100;
                _currentVideoPercentage = currentPercentage.roundToDouble();
              });
            },
            onInit: ({required Duration duration, required DateTime screenOpenTime}) async {
              AnalyticsService.instance?.sendEvent(
                AnalyticsEvent.videoInitialized,
                {
                  AnalyticsTrackingProperties.source.name: Position.exploreScreen.name,
                  AnalyticsTrackingProperties.showId.name: widget.exploreShow.showId,
                  AnalyticsTrackingProperties.showName.name: widget.exploreShow.showName,
                  AnalyticsTrackingProperties.reelId.name: widget.exploreShow.reelId,
                  AnalyticsTrackingProperties.sequence.name: widget.exploreShow.sequence,
                  AnalyticsTrackingProperties.duration.name: duration.inMilliseconds,
                  AnalyticsTrackingProperties.networkType.name:
                      (await Connectivity().checkConnectivity()).map((e) => e.name).join('.'),
                  AnalyticsTrackingProperties.screenLoadTime.name:
                      DateTime.now().difference(screenOpenTime).inMilliseconds,
                },
              );
            },
            customController: ExploreScreenReelController(
              onPlayBackInteraction: ({bool? isReplay, required bool playPressed}) {},
              changeVisibility: ({bool? isHidden}) {},
              controllerState: context.read<ControllerState>(),
            ),
          ),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          width: MediaQuery.sizeOf(context).width,
          child: ExploreScreenMetadata(
            pageController: widget.pageController,
            exploreShow: widget.exploreShow,
            currentVideoPercentage: _currentVideoPercentage,
          ),
        ),
      ],
    );
  }
}

class ExploreScreenMetadata extends StatelessWidget {
  final PageController pageController;
  final ExploreShow exploreShow;
  final double currentVideoPercentage;

  const ExploreScreenMetadata({
    super.key,
    required this.exploreShow,
    required this.pageController,
    required this.currentVideoPercentage,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          bottom: 0,
          right: 0,
          left: 0,
          top: 0,
          child: IgnorePointer(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    AppColor.baseBlack.withValues(alpha: 1),
                    AppColor.baseBlack.withValues(alpha: 0.4),
                    AppColor.baseBlack.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            ShowDescription(
              exploreShow: exploreShow,
              currentVideoPercentage: currentVideoPercentage,
            ),
            Spacer(),
            ReelActions(
              pageController: pageController,
              onLike: () {
                context
                    .read<UserReactionBloc>()
                    .toggleReaction(entityId: exploreShow.showId, entityType: EntityType.show, reaction: Reaction.like);
              },
              onBookmark: () {
                context.read<UserReactionBloc>().toggleReaction(
                    entityId: exploreShow.showId, entityType: EntityType.show, reaction: Reaction.bookmark);
              },
              onList: () {
                context.pushNamed('reel',
                    pathParameters: {'id': exploreShow.showId}, queryParameters: {'openList': 'true'});
              },
              onShare: () async {
                SharingService().shareShow(
                  context: context,
                  source: Position.exploreScreen.name,
                  name: exploreShow.showName,
                  description: exploreShow.description,
                  id: exploreShow.showId,
                  thumbnailUrl: exploreShow.thumbnailUrl,
                );
              },
              likeEntityType: EntityType.show,
              likeEntityId: exploreShow.showId,
              bookmarkEntityType: EntityType.show,
              bookmarkEntityId: exploreShow.showId,
              likeCount: exploreShow.likes,
              bookmarkCount: exploreShow.bookmarks,
            ),
          ],
        ),
      ],
    );
  }
}

class ShowDescription extends StatefulWidget {
  const ShowDescription({
    super.key,
    required this.exploreShow,
    required this.currentVideoPercentage,
  });

  final ExploreShow exploreShow;
  final double currentVideoPercentage;

  @override
  State<ShowDescription> createState() => _ShowDescriptionState();
}

class _ShowDescriptionState extends State<ShowDescription> with TickerProviderStateMixin {
  bool _showButton = false;
  Offset offset = Offset(-0.8, 0);
  double _opacity = 0;

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(seconds: 5), () {
      if (mounted) {
        setState(() {
          _showButton = true;
        });
        Future.delayed(Duration(milliseconds: 100), () {
          if (mounted) {
            setState(() {
              offset = Offset(0, 0);
            });
          }
        });
        Future.delayed(Duration(milliseconds: 500), () {
          if (mounted) {
            setState(() {
              _opacity = 1;
            });
          }
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.sizeOf(context).width - 66,
      padding: const EdgeInsets.only(left: AppSpacing.m, bottom: AppSpacing.m),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.exploreShow.showName,
            style: AppText.heading3,
          ),
          SizedBox(height: AppSpacing.s),
          ExpandableReadMoreText(
            text: widget.exploreShow.description,
            maxTextLines: 2,
          ),
          SizedBox(height: AppSpacing.m),
          if (_showButton)
            AnimatedSlide(
              offset: offset,
              duration: Duration(seconds: 1),
              curve: Curves.easeInOut,
              child: AnimatedOpacity(
                duration: Duration(milliseconds: 500),
                opacity: _opacity,
                child: DashButton(
                  label: 'Watch Now',
                  onPressed: () {
                    context.pushNamed(
                      'reel',
                      pathParameters: {
                        'id': widget.exploreShow.showId,
                      },
                      queryParameters: {
                        RouteQueryParams.videoStartPercentage.name: widget.currentVideoPercentage.toString(),
                        RouteQueryParams.source.name: Position.exploreScreen.name,
                      },
                    );
                  },
                  name: AnalyticsEvent.watchNow,
                  textStyle: AppText.body1.copyWith(color: AppColor.primary),
                  prefix: Icon(
                    Icons.play_arrow,
                    size: 24,
                  ),
                  borderRadius: AppBorder.xxl,
                  useTinted: true,
                  smallButton: true,
                ),
              ),
            )
        ],
      ),
    );
  }
}
