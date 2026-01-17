import 'package:analytics/analytics.dart';
import 'package:analytics/models/analytics_data.dart';
import 'package:analytics/utils/event_utils.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:component_library/components/dash_touchable.dart';
import 'package:core/models/banner_content.dart';
import 'package:core/models/layout.dart';
import 'package:core/models/show_extension.dart';
import 'package:core/models/show_metadata.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:reels/ui/screens/home/components/banner/banner_normal_slide.dart';

class ShowBanner extends StatefulWidget {
  final BannerShow show;
  final CarouselSliderController carouselController;
  final int index;
  final LayoutSubSection layoutSubSection;
  final double aspectRatio;
  final ValueNotifier<bool> audioStateNotifier;
  final int currentIndex;

  const ShowBanner({
    super.key,
    required this.show,
    required this.index,
    required this.carouselController,
    required this.layoutSubSection,
    required this.aspectRatio,
    required this.audioStateNotifier,
    required this.currentIndex,
  });

  @override
  State<ShowBanner> createState() => _ShowBannerState();
}

class _ShowBannerState extends State<ShowBanner> {
  int currentProgress = -1;

  bool finished = false;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;

    return DashAnalytics(
      data: AnalyticsData(
        id: widget.show.id,
        source: widget.layoutSubSection.name,
        xPos: widget.index,
        yPos: widget.currentIndex,
        parentId: widget.layoutSubSection.id,
        properties: getEventData(
          show: widget.show,
        ),
      ),
      child: Builder(builder: (context) {
        return DashTouchable(
          semanticLabel: 'Banner for ${widget.show.name}',
          key: const Key('banner_carousel_touchable'),
          enableImpressionTracking: true,
          onTap: () {
            context.pushNamed(
              'reel',
              pathParameters: {'id': widget.show.id},
              queryParameters: {
                'source': widget.layoutSubSection.name.name,
                'xPos': widget.index.toString(),
                'yPos': widget.currentIndex.toString(),
              },
            );
          },
          name: AnalyticsEvent.showOpen,
          child: BannerNormalSlide(
            imageUrl: widget.show.image(
              ShowMetadataType.thumbnail4X5,
            ),
            screenWidth: screenWidth,
            aspectRatio: widget.aspectRatio,
          ),
        );
      }),
    );
  }
}
