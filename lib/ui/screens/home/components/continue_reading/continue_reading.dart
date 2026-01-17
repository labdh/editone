import 'dart:math';

import 'package:analytics/analytics.dart';
import 'package:analytics/models/analytics_data.dart';
import 'package:component_library/component_library.dart';
import 'package:core/models/show.dart';
import 'package:core/services/firebase_remote_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:reels/models/enums/positions.dart';
import 'package:reels/ui/screens/home/components/base_home_screen_module.dart';
import 'package:reels/ui/screens/home/components/show_vertical_card.dart';
import 'package:reels/ui/screens/my-shows/bloc/user_history_bloc.dart';

class ContinueReading extends BaseHomeScreenModule {
  final List<Show> shows;
  final Show? sourceShow;
  final bool applyScrollLimit;
  final bool showAllShowsButton;

  const ContinueReading({
    super.key,
    required super.layoutSubSection,
    required this.shows,
    super.index,
    this.sourceShow,
    this.applyScrollLimit = true,
    this.showAllShowsButton = true,
  });

  @override
  ContinueReadingState createState() => ContinueReadingState();
}

class ContinueReadingState extends State<ContinueReading> {
  bool isLoading = false;
  List<Show> sortedShows = [];
  String? genre;
  final minShowsToShow = FirebaseRemoteConfigService().getInt(FirebaseRemoteConfigKeys.minShowsInHorizontalList.name);
  final viewAllMinShows = FirebaseRemoteConfigService().getInt(FirebaseRemoteConfigKeys.viewAllMinShows.name);

  @override
  void initState() {
    super.initState();
    sortedShows = widget.shows;
  }

  @override
  void didUpdateWidget(covariant ContinueReading oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.shows != widget.shows) {
      setState(() {
        sortedShows = widget.shows;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading || widget.shows.isEmpty) {
      return Container();
    }

    return DashAnalytics(
      data: AnalyticsData(
        id: widget.layoutSubSection.id,
        source: Position.homeScreen,
      ),
      child: BlocBuilder<UserHistoryBloc, UserHistoryState>(builder: (context, state) {
        if (state is UserHistoryLoading) {
          sortedShows = state.history.map((e) => e.show).toList();
        } else if (state is UserHistoryLoaded) {
          sortedShows = state.history.map((e) => e.show).toList();
        }

        if (sortedShows.isEmpty) {
          return Container();
        }

        return Padding(
          padding: const EdgeInsets.only(top: AppSpacing.m, left: AppSpacing.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DashTouchable(
                  name: AnalyticsEvent.viewAllShows,
                  onTap: (widget.shows.length > viewAllMinShows)
                      ? () {
                          context.push('/show-list', extra: {
                            'classifiers': widget.layoutSubSection.classifiers,
                            'title': widget.layoutSubSection.title,
                            'source': Position.homeScreen.name,
                          });
                        }
                      : null,
                  child: Container(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                              Column(
                                children: [
                                  Row(
                                    children: [
                                      Text(widget.layoutSubSection.title, style: AppText.heading2),
                                    ],
                                  ),
                                ],
                              ),
                            ]),
                            if (widget.shows.length > viewAllMinShows)
                              Container(
                                padding: const EdgeInsets.all(AppSpacing.xs),
                                margin: const EdgeInsets.only(right: AppSpacing.m),
                                child: const Icon(
                                  Icons.arrow_forward_ios,
                                  size: 16,
                                  color: AppColor.baseWhite,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  )),
              const SizedBox(
                height: AppSpacing.m,
              ),
              SizedBox(
                height: 180,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: widget.applyScrollLimit ? min(minShowsToShow, sortedShows.length) : sortedShows.length,
                  itemBuilder: (context, index) {
                    bool isLast = index ==
                        (widget.applyScrollLimit ? min(minShowsToShow, sortedShows.length) : sortedShows.length) - 1;
                    switch (widget.layoutSubSection.name) {
                      default:
                        return ShowCardVertical(
                          sourceShow: widget.sourceShow,
                          show: sortedShows[index],
                          xPos: index,
                          yPos: widget.index,
                          type: widget.layoutSubSection.name,
                          isLastItem: isLast,
                        );
                    }
                  },
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
