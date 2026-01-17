import 'package:analytics/analytics.dart';
import 'package:analytics/services/analytics_service.dart';
import 'package:analytics/utils/event_utils.dart';
import 'package:component_library/component_library.dart';
import 'package:core/core.dart';
import 'package:core/models/base_enum.dart';
import 'package:core/models/reel.dart';
import 'package:core/models/show.dart';
import 'package:core/services/firebase_remote_config.dart';
import 'package:dash_video_player/bloc.dart';
import 'package:dash_video_player/controller_state.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:reels/bloc/ads_cubit/ads_cubit.dart';
import 'package:reels/models/enums/positions.dart';
import 'package:reels/ui/base/base_page.dart';
import 'package:reels/ui/screens/my-shows/bloc/user_history_bloc.dart';
import 'package:reels/ui/screens/reel/bloc/next-show/next_show_bloc.dart';
import 'package:reels/ui/screens/reel/components/reel_list.dart';
import 'package:reels/ui/screens/reel/reel_body.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../home/bloc/home_bloc.dart';
import 'bloc/reels/reels_bloc.dart';
import 'bloc/show/show_bloc.dart';

class ReelScreen extends BasePage {
  final String id;
  final bool openEpisodeList;
  final String source;
  final Map<String, dynamic>? data;
  final double videoStartPercentage;
  final String? initialReelId;

  const ReelScreen({
    required this.id,
    required this.source,
    this.data,
    this.openEpisodeList = false,
    this.videoStartPercentage = 0.0,
    this.initialReelId,
    super.key,
  });

  @override
  ReelScreenState createState() => ReelScreenState();
}

class ReelScreenState extends BaseState<ReelScreen> with BasicPage {
  late PageController pageController;
  late final ShowBloc _showBloc;
  late final ReelsBloc _reelsBloc;
  late final NextShowBloc _nextShowBloc;
  late final PreloadCubit _preloadCubit;
  late final HomeBloc _homeBloc;
  late final UserHistoryBloc _userHistoryBloc;
  bool needToOpenList = false;
  int startSequence = 0;
  Show? show;
  int totalReels = 0;
  int currentReelSeq = 0;
  Show? nextShow;
  double videoStartPercentage = 0.0;
  int currentIndex = 0;
  final reelFinishProgress = FirebaseRemoteConfigService().getDouble(FirebaseRemoteConfigKeys.reelFinishProgress.name);

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();
    _homeBloc = BlocProvider.of<HomeBloc>(context);
    _userHistoryBloc = context.read<UserHistoryBloc>();
    _showBloc = context.read<ShowBloc>();
    _reelsBloc = context.read<ReelsBloc>();
    _nextShowBloc = context.read<NextShowBloc>();
    _preloadCubit = BlocProvider.of<PreloadCubit>(context);

    if (_showBloc.state is ShowLoadedState) {
      if (_showBloc.state.showId != widget.id) {
        _showBloc.add(ShowLoadEvent(
          id: widget.id,
          emitLoading: true,
        ));
      }
    } else {
      if (_showBloc.state is! ShowLoadingState) {
        _showBloc.add(ShowLoadEvent(
          id: widget.id,
          emitLoading: true,
        ));
      }
    }

    if (_reelsBloc.state is ReelsLoadedState) {
      if (_reelsBloc.state.showId != widget.id) {
        _reelsBloc.add(ReelsLoadEvent(
          showId: widget.id,
          emitLoading: true,
        ));
      }
    } else {
      if (_reelsBloc.state is! ReelsLoadingState) {
        _reelsBloc.add(ReelsLoadEvent(
          showId: widget.id,
          emitLoading: true,
        ));
      }
    }

    pageController = PageController(onAttach: (_) => setCurrentReel());
    if (widget.openEpisodeList) {
      needToOpenList = true;
    }
  }

  @override
  void dispose() {
    WakelockPlus.disable();
    _preloadCubit.disposeCurrent();
    final currentShow = show;
    if (currentShow != null) {
      _userHistoryBloc.add(
        UserHistorySet(
          show: currentShow,
          currentReelSequence: currentReelSeq,
          totalReels: totalReels,
        ),
      );
    }
    _homeBloc.add(HomeLoadEvent());

    if (_showBloc.state is ShowLoadedState) {
      if (_showBloc.state.showId != widget.id) {
        _showBloc.add(ShowLoadEvent(id: widget.id));
      }
    } else {
      if (_showBloc.state is! ShowLoadingState) {
        _showBloc.add(ShowLoadEvent(id: widget.id));
      }
    }

    if (_reelsBloc.state is ReelsLoadedState) {
      if (_reelsBloc.state.showId != widget.id) {
        _reelsBloc.add(ReelsLoadEvent(showId: widget.id));
      }
    } else {
      if (_reelsBloc.state is! ReelsLoadingState) {
        _reelsBloc.add(ReelsLoadEvent(showId: widget.id));
      }
    }

    super.dispose();
  }

  void handleReelListOpenOnInit() {
    if (widget.openEpisodeList) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Future.delayed(Duration(milliseconds: 500), () {
          final showState = _showBloc.state;
          if (!mounted) {
            return;
          }
          if (showState is! ShowLoadedState || showState.showId != widget.id) {
            Future.delayed(Duration(milliseconds: 100), () {
              logger.d('Show not loaded yet, retrying');
              handleReelListOpenOnInit();
            });
            return;
          }
          showDashBottomSheet(
            title: showState.show.name,
            showCloseButton: true,
            context: context,
            child: MultiBlocProvider(
              providers: [
                BlocProvider<ShowBloc>.value(
                  value: _showBloc,
                ),
                BlocProvider<ReelsBloc>.value(
                  value: _reelsBloc,
                ),
              ],
              child: ReelList(
                pageController: pageController,
              ),
            ),
          );
        });
      });
    }
  }

  void setCurrentReel() {
    final show = _showBloc.state is ShowLoadedState ? (_showBloc.state as ShowLoadedState).show : null;

    final reelsState = _reelsBloc.state;
    if (reelsState is! ReelsLoadedState) {
      return;
    }

    var reel = reelsState.reels.first;

    try {
      reel = reelsState.reels
          .where((reel) => reel.history != null && (reel.history?.progress ?? 0) > 0)
          .reduce((a, b) => a.sequence > b.sequence ? a : b);
    } catch (e) {
      //
    }

    if ((reel.history?.progress ?? 0) >= reelFinishProgress) {
      _preloadCubit.pauseAnyPlayingController();

      //If the reel is completed, move to the next reel
      reel = reelsState.reels.where((it) => it.sequence == reel.sequence + 1).firstOrNull ?? reel;
    }

    videoStartPercentage = widget.videoStartPercentage;

    Reel? nextReel;
    if (widget.initialReelId != null) {
      final initialReel = reelsState.reels.where((reel) => reel.id == widget.initialReelId).firstOrNull;
      nextReel = initialReel;
    } else if ((reel.history?.progress ?? 0) > 0.95) {
      nextReel = reelsState.reels.where((reel) => reel.sequence == reel.sequence + 1).firstOrNull;
      if (reel == reelsState.reels.lastOrNull) {
        nextReel = reel;
        videoStartPercentage = 0.001; // this is to handle the case where the last reel is completed
      }
    } else {
      nextReel = null;
    }
    reel = nextReel ?? reel;
    startSequence = reel.sequence;
    final int index = reelsState.reels.indexWhere((r) => r.id == reel.id);

    if (pageController.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() {
          currentReelSeq = reel.sequence;
        });
      });
      pageController.jumpToPage(index);
      _preloadCubit.videoIndexChanged(index);
      currentIndex = index;
      _reelsBloc.add(ReelsChangeActiveEvent(nextIndex: index));
    }

    AnalyticsService.instance?.sendEvent(
      AnalyticsEvent.showOpen,
      getEventData(
        show: show,
        reel: reel,
        source: widget.source,
        properties: widget.data,
      ),
    );
  }

  @override
  Widget pageBody() {
    return ChangeNotifierProvider(
      create: (context) => ControllerState(
        ccEnabled: false,
      ),
      child: BlocListener<NextShowBloc, NextShowState>(
        listener: (BuildContext context, NextShowState state) {
          if (state is NextShowLoaded) {
            setState(() {
              nextShow = state.show;
            });
          }
        },
        child: BlocConsumer<ShowBloc, ShowState>(
          listener: (BuildContext context, ShowState state) {
            if (state is ShowLoadedState && state.showId != widget.id) {
              _showBloc.add(ShowLoadEvent(id: widget.id));
              _preloadCubit.fetch(currentIndex);
            } else if (state is ShowLoadedState) {
              _nextShowBloc.add(NextShowLoadEvent(showId: widget.id));
            }
          },
          builder: (context, showState) {
            return BlocConsumer<ReelsBloc, ReelsState>(
              listener: (BuildContext context, ReelsState state) {
                if (state is ReelsLoadedState && state.showId != widget.id) {
                  _reelsBloc.add(ReelsLoadEvent(showId: widget.id));
                  _preloadCubit.fetch(currentIndex);
                }
              },
              builder: (context, reelsState) {
                if (showState is! ShowLoadedState ||
                    showState.show.id != widget.id ||
                    reelsState is! ReelsLoadedState ||
                    reelsState.showId != widget.id ||
                    reelsState.reels.isEmpty) {
                  return Container(
                    color: AppColor.baseBlack,
                    child: Center(
                      child: CupertinoActivityIndicator(),
                    ),
                  );
                }
                totalReels = reelsState.reels.length;
                show = showState.show;

                if (needToOpenList) {
                  needToOpenList = false;
                  handleReelListOpenOnInit();
                }

                return BlocBuilder<PreloadCubit, PreloadState>(
                    builder: (BuildContext context, PreloadState preloadState) {
                  return ColoredBox(
                    color: AppColor.baseBlack,
                    child: SafeArea(
                      child: Stack(
                        children: [
                          PageView.builder(
                              scrollDirection: Axis.vertical,
                              controller: pageController,
                              padEnds: false,
                              itemCount: reelsState.reels.length + (nextShow != null ? 1 : 0),
                              onPageChanged: (index) {
                                if (preloadState.controllers[index] == null && !preloadState.isLoading) {
                                  _preloadCubit.videoIndexChanged(index);
                                }
                                if (currentIndex == index) return;
                                if (index == reelsState.reels.length && nextShow != null) {
                                  showDashSnackBar(
                                    message: 'Now playing ${nextShow!.name}',
                                    context: context,
                                    showToast: true,
                                    iconAssetPath: 'assets/icons/next_show.png',
                                    toastGravity: ToastGravity.TOP,
                                  );

                                  context.pushReplacementNamed(
                                    'next-reel',
                                    pathParameters: {'id': nextShow!.id},
                                  );
                                  return;
                                }

                                currentReelSeq = reelsState.reels[index].sequence;

                                if (!preloadState.isLoading) {
                                  _preloadCubit.videoIndexChanged(index);
                                }

                                Future.delayed(
                                  Duration(milliseconds: 100),
                                  () {
                                    _preloadCubit.pauseAnyPlayingController();
                                    context.read<AdsCubit>().showAd(
                                          sequence: reelsState.reels[index].sequence,
                                          entityId: reelsState.reels[index].id,
                                          startSequence: startSequence,
                                        );
                                  },
                                );

                                _reelsBloc.add(ReelsChangeActiveEvent(nextIndex: index));
                              },
                              itemBuilder: (BuildContext context, int index) {
                                if (preloadState.controllers[index] == null && !preloadState.isLoading) {
                                  if (mounted) {
                                    _preloadCubit.fetch(index);
                                  }
                                }

                                if (preloadState.isLoading ||
                                    preloadState.controllers[index] == null ||
                                    !preloadState.controllers[index]!.value.isInitialized) {
                                  _preloadCubit.initializeController(index);
                                  return CupertinoActivityIndicator();
                                }

                                return ReelBody(
                                  onLoad: screenLoaded,
                                  pageController: pageController,
                                  showId: widget.id,
                                  reelId: reelsState.reels[index].id,
                                  source: widget.source,
                                  videoStartPercentage: videoStartPercentage,
                                  videoPlayerController: preloadState.controllers[index]!,
                                );
                              }),
                        ],
                      ),
                    ),
                  );
                });
              },
            );
          },
        ),
      ),
    );
  }

  @override
  BaseEnum screenName() => Position.reelScreen;
}
