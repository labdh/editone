import 'package:analytics/enums/analytics_enum.dart';
import 'package:analytics/utils/event_utils.dart';
import 'package:component_library/component_library.dart';
import 'package:component_library/utils/dialog_utils.dart';
import 'package:core/models/reel.dart';
import 'package:core/models/show.dart';
import 'package:dash_video_player/bloc.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:reels/ui/components/expandable_read_more_text.dart';
import 'package:reels/ui/components/show_tag.dart';
import 'package:reels/ui/screens/reel/bloc/reels/reels_bloc.dart';
import 'package:reels/ui/screens/reel/bloc/show/show_bloc.dart';

class ReelList extends StatelessWidget {
  final PageController pageController;

  const ReelList({
    super.key,
    required this.pageController,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ShowBloc, ShowState>(
      builder: (BuildContext context, ShowState currShowState) {
        return BlocBuilder<ReelsBloc, ReelsState>(
          builder: (BuildContext context, ReelsState currReelsState) {
            if (currShowState is! ShowLoadedState ||
                currReelsState is! ReelsLoadedState ||
                currReelsState.reels.isEmpty) {
              return Container();
            }

            final currentReel = currReelsState.reels[currReelsState.currentIndex];
            //TODO: Season support
            // final currentSeason = reels[reelsState.currentIndex].season;
            // final allSeasons = reels.map((reel) => reel.season).toSet().toList();

            PreloadCubit _preloadCubit = BlocProvider.of<PreloadCubit>(context);

            return Padding(
              padding: const EdgeInsets.all(AppSpacing.s),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (currShowState.show.description.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.s),
                    ExpandableReadMoreText(maxTextLines: 3, text: currShowState.show.description),
                  ],
                  if (currShowState.show.tags.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.s),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: currShowState.show.tags.take(3).map((tag) => ShowTag(tag: tag)).toList(),
                      ),
                    )
                  ],
                  const SizedBox(height: AppSpacing.s),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(context).size.height * 0.5,
                    ),
                    child: LayoutBuilder(builder: (context, constraints) {
                      final maxWidth = 64;

                      final numCardsPerRow = (constraints.maxWidth / maxWidth).floor();
                      final cardWidth = constraints.maxWidth / numCardsPerRow;
                      return SingleChildScrollView(
                        child: Wrap(
                          children: currReelsState.reels.asMap().entries.map((entry) {
                            final reel = entry.value;
                            final index = entry.key;
                            return ReelCard(
                              show: currShowState.show,
                              reel: reel,
                              size: cardWidth,
                              selected: currReelsState.currentIndex == index,
                              onTap: () {
                                final currReelLocked = reel.lockData.locked;
                                final preReelLocked =
                                    index > 0 ? currReelsState.reels[index - 1].lockData.locked : false;

                                if (currReelLocked && preReelLocked) {
                                  showDashDialog(
                                      context: context,
                                      content: DashDialogContent(
                                        child: Column(
                                          children: [
                                            Text(
                                              "Don't Miss Out!",
                                              style: AppText.heading2,
                                            ),
                                            const SizedBox(height: AppSpacing.xs),
                                            Text(
                                              "The story is just getting interesting.",
                                              style: AppText.body2,
                                            ),
                                          ],
                                        ),
                                      ),
                                      actions: [
                                        DashDialogAction(
                                          primary: true,
                                          label: 'Play Next',
                                          onPressed: () {
                                            pageController.jumpToPage(currentReel.sequence);
                                            Navigator.of(context).pop();
                                            Navigator.of(context).pop();
                                          },
                                        ),
                                        DashDialogAction(
                                          label: 'Cancel',
                                          onPressed: () {
                                            Navigator.of(context).pop();
                                          },
                                        ),
                                      ]);
                                } else {
                                  _preloadCubit.pauseAnyPlayingController();
                                  _preloadCubit.videoIndexChanged(index);

                                  pageController.jumpToPage(index);
                                  Navigator.of(context).pop();
                                }
                              },
                            );
                          }).toList(),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class ReelCard extends StatelessWidget {
  final Show show;
  final Reel reel;
  final bool selected;
  final void Function() onTap;
  final double size;

  const ReelCard({
    super.key,
    required this.reel,
    required this.show,
    required this.onTap,
    this.selected = false,
    this.size = 48,
  });

  @override
  Widget build(BuildContext context) {
    final isRead = (reel.lockData.locked == false) && (reel.history != null);
    late final Color cardColor;
    late final Color borderColor;
    switch (isRead) {
      case true:
        cardColor = selected ? AppColor.primary : AppColor.primary2;
        borderColor = selected ? AppColor.primary : AppColor.primary2;
        break;
      case false:
        cardColor = selected ? AppColor.primary : AppColor.black2;
        borderColor = selected ? AppColor.primary : AppColor.baseGray;
        break;
    }

    return SizedBox(
      width: size,
      height: size,
      child: DashTouchable(
        name: AnalyticsEvent.reelCard,
        data: getEventData(reel: reel, show: show),
        onTap: onTap,
        child: Stack(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.xxs),
              //TODO: Fix this
              margin: const EdgeInsets.all(AppSpacing.xxs * 1.5),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(AppBorder.m),
                border: Border.all(
                  color: borderColor,
                  width: 1.5,
                ),
              ),
              child: Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (reel.lockData.locked == true) ...[
                      SvgPicture.asset(
                        'assets/svg/lock-filled.svg',
                        width: 16,
                        height: 16,
                        color: selected ? AppColor.baseWhite : null,
                      ),
                      const SizedBox(width: AppSpacing.xxs),
                    ],
                    Text(
                      reel.sequence.toString(),
                      style: selected ? AppText.heading3 : AppText.body1,
                    ),
                  ],
                ),
              ),
            ),
            if ((reel.lockData.locked || isRead) && !selected)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                top: 0,
                child: Container(
                  color: AppColor.black1.withOpacity(0.45),
                ),
              )
          ],
        ),
      ),
    );
  }
}
