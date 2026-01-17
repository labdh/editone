import 'package:analytics/models/analytics_data.dart';
import 'package:component_library/component_library.dart';
import 'package:core/models/show.dart';
import 'package:flutter/material.dart';
import 'package:reels/models/enums/positions.dart';
import 'package:reels/ui/screens/home/components/base_home_screen_module.dart';
import 'package:reels/ui/screens/home/components/show_vertical_card.dart';

class HorizontalRankingView extends BaseHomeScreenModule {
  final List<Show> shows;
  final Show? sourceShow;
  final bool applyScrollLimit;
  final bool showAllShowsButton;

  const HorizontalRankingView({
    super.key,
    required super.layoutSubSection,
    required this.shows,
    super.index,
    this.sourceShow,
    this.applyScrollLimit = true,
    this.showAllShowsButton = true,
  });

  @override
  HorizontalRankingViewState createState() => HorizontalRankingViewState();
}

class HorizontalRankingViewState extends State<HorizontalRankingView> {
  bool isLoading = false;
  List<Show> sortedShows = [];
  String? genre;

  double getHeight() {
    return 180;
  }

  @override
  void initState() {
    super.initState();
    sortedShows = widget.shows;
  }

  @override
  void didUpdateWidget(covariant HorizontalRankingView oldWidget) {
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
      child: Builder(builder: (context) {
        return Padding(
          padding: const EdgeInsets.only(top: AppSpacing.l, left: AppSpacing.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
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
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(
                height: AppSpacing.m,
              ),
              SizedBox(
                height: getHeight(),
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: sortedShows.length,
                  itemBuilder: (context, index) {
                    bool isLastItem = index == sortedShows.length - 1;
                    switch (widget.layoutSubSection.name) {
                      default:
                        return Stack(
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: AppSpacing.m * 2,
                                ),
                                ShowCardVertical(
                                  width: 90,
                                  nameVisible: true,
                                  sourceShow: widget.sourceShow,
                                  show: sortedShows[index],
                                  xPos: index,
                                  yPos: widget.index,
                                  type: widget.layoutSubSection.name,
                                  autoStartPadding: false,
                                  isLastItem: isLastItem,
                                ),
                              ],
                            ),
                            Positioned(
                              left: AppSpacing.m,
                              child: ShaderMask(
                                shaderCallback: (bounds) => LinearGradient(
                                  colors: [
                                    AppColor.baseWhite,
                                    AppColor.gray1,
                                  ],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ).createShader(bounds),
                                child: Stack(
                                  children: [
                                    // Border text
                                    Text(
                                      '${index + 1}',
                                      style: AppText.display.copyWith(
                                        fontSize: 68,
                                        foreground: Paint()
                                          ..style = PaintingStyle.stroke
                                          ..strokeWidth = 0.5
                                          ..color = AppColor.baseGray,
                                      ),
                                    ),
                                    // Main text
                                    Text(
                                      '${index + 1}',
                                      style: AppText.display.copyWith(
                                        fontSize: 68,
                                        shadows: [
                                          Shadow(
                                            offset: Offset(1.0, 1.0),
                                            blurRadius: 20.0,
                                            color: AppColor.baseGray,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          ],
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
