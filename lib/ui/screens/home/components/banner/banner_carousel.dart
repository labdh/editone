import 'package:carousel_slider/carousel_slider.dart';
import 'package:component_library/component_library.dart';
import 'package:core/enums/banner_content_type.dart';
import 'package:core/models/banner_content.dart';
import 'package:flutter/material.dart';
import 'package:reels/ui/screens/home/components/banner/banner_indicator.dart';
import 'package:reels/ui/screens/home/components/base_home_screen_module.dart';
import 'package:reels/ui/screens/home/components/show_banner.dart';
import 'package:visibility_detector/visibility_detector.dart';

class BannerCarousel extends BaseHomeScreenModule {
  final List<BannerContent> bannerContents;

  const BannerCarousel({
    super.key,
    required this.bannerContents,
    required super.layoutSubSection,
  });

  @override
  BannerCarouselState createState() => BannerCarouselState();
}

class BannerCarouselState extends State<BannerCarousel> {
  int _currentIndex = 0;
  CarouselSliderController carouselController = CarouselSliderController();
  final ValueNotifier<bool> audioStateNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<bool> videoStateNotifier = ValueNotifier<bool>(false);

  final int _duration = 5;
  bool _isInView = true;
  bool isDisposed = false;

  int initialIndex = 0;
  List<BannerContent> currentContentList = [];
  List<BannerContentType> allowedContentType = [
    BannerContentType.show,
  ];

  @override
  void initState() {
    super.initState();
    if (initialIndex >= widget.bannerContents.length) {
      initialIndex = 0;
    }
    _currentIndex = initialIndex;
    currentContentList = [
      ...widget.bannerContents.where((content) => allowedContentType.contains(content.contentType))
    ];
  }

  @override
  void didUpdateWidget(BannerCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.bannerContents.length != widget.bannerContents.length) {
      carouselController.jumpToPage(0);
      _currentIndex = 0;
    }
    currentContentList = [
      ...widget.bannerContents.where((content) => allowedContentType.contains(content.contentType))
    ];
  }

  @override
  void dispose() {
    isDisposed = true;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.sizeOf(context).width;
    const aspectRatio = 4 / 5;

    if (currentContentList.isEmpty) {
      return Container();
    }
    final currentContentData =
        currentContentList[(_currentIndex + currentContentList.length) % currentContentList.length].data;
    final currentContentType =
        currentContentList[(_currentIndex + currentContentList.length) % currentContentList.length].contentType;
    final isCurrentContentShowType = (currentContentType == BannerContentType.show);

    return Padding(
      padding: const EdgeInsets.only(
        bottom: AppSpacing.xs,
      ),
      child: Builder(
        builder: (context) {
          return RepaintBoundary(
            child: Column(
              children: [
                Stack(
                  children: [
                    VisibilityDetector(
                      key: const Key('banner_carousel'),
                      onVisibilityChanged: (VisibilityInfo info) {
                        if (info.visibleFraction == 0) {
                          if (_isInView && !isDisposed) {
                            setState(() {
                              _isInView = false;
                            });
                          }
                        } else {
                          if (!_isInView && !isDisposed) {
                            setState(() {
                              _isInView = true;
                            });
                          }
                        }
                      },
                      child: Stack(
                        children: [
                          Column(
                            children: [
                              CarouselSlider.builder(
                                itemBuilder: (context, index, pageViewIndex) {
                                  final currentContent = currentContentList[index].data;
                                  final currentContentType = currentContentList[index].contentType;
                                  switch (currentContentType) {
                                    case BannerContentType.show:
                                      return Builder(
                                        builder: (context) {
                                          return ShowBanner(
                                            show: currentContent as BannerShow,
                                            index: index,
                                            carouselController: carouselController,
                                            layoutSubSection: widget.layoutSubSection,
                                            aspectRatio: aspectRatio,
                                            audioStateNotifier: audioStateNotifier,
                                            currentIndex: _currentIndex,
                                          );
                                        },
                                      );
                                    default:
                                      return Container();
                                  }
                                },
                                itemCount: currentContentList.length,
                                carouselController: carouselController,
                                options: CarouselOptions(
                                  height: screenWidth / aspectRatio,
                                  initialPage: initialIndex,
                                  viewportFraction: 1,
                                  autoPlay: _isInView,
                                  autoPlayInterval: Duration(seconds: _duration),
                                  onPageChanged: (index, reason) {
                                    setState(() {
                                      _currentIndex = index;
                                    });
                                  },
                                ),
                              ),
                            ],
                          ),
                          //Bottom Gradient
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: IgnorePointer(
                              child: Container(
                                width: screenWidth,
                                height: 135,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                    colors: [
                                      AppColor.black1,
                                      AppColor.black1,
                                      AppColor.black1.withValues(alpha: 0),
                                    ],
                                    stops: const [0.0, 0.2, 1.0],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          //Text
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                IgnorePointer(
                                  child: (isCurrentContentShowType)
                                      ? Column(
                                          children: [
                                            const SizedBox(
                                              height: AppSpacing.xxs,
                                            ),
                                            Text(
                                              (currentContentData).name,
                                              overflow: TextOverflow.ellipsis,
                                              style: AppText.heading2,
                                              textAlign: TextAlign.center,
                                              maxLines: 2,
                                            ),
                                          ],
                                        )
                                      : null,
                                ),
                                const SizedBox(
                                  height: AppSpacing.s,
                                ),
                                BannerIndicator(
                                  count: currentContentList.length,
                                  currentIndex: _currentIndex,
                                ),
                                const SizedBox(
                                  height: AppSpacing.m,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    //Top Gradient
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      child: Container(
                        width: screenWidth,
                        height: screenWidth * aspectRatio * 0.4,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              AppColor.baseBlack.withValues(alpha: 1),
                              AppColor.baseBlack.withValues(alpha: 1),
                              AppColor.baseBlack.withValues(alpha: 0.5),
                              AppColor.baseBlack.withValues(alpha: 0),
                            ],
                            stops: const [0.0, 0.2, 0.7, 1.0],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
