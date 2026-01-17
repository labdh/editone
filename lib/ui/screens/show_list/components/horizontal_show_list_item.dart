import 'package:analytics/analytics.dart';
import 'package:analytics/components/dash_impression.dart';
import 'package:analytics/enums/analytics_entity_type.dart';
import 'package:analytics/models/analytics_data.dart';
import 'package:component_library/component_library.dart';
import 'package:core/components/dash_cached_image.dart';
import 'package:core/models/base_enum.dart';
import 'package:core/models/show.dart';
import 'package:core/models/show_extension.dart';
import 'package:core/models/show_metadata.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:reels/config/constants/router_query_params.dart';
import 'package:reels/models/enums/positions.dart';

class HorizontalShowListItem extends StatelessWidget {
  final Show show;
  final int yPos;
  final BaseEnum source;
  final bool replaceRoutes;
  final bool isBlockbusterShow;
  final bool isUpcomingBlockbusterShow;
  final int timeLeft;
  final Function? onTimerEnd;
  final Map<String, dynamic>? properties;
  final String? parentId;
  final AnalyticsEntityType? parentEntityType;

  const HorizontalShowListItem({
    super.key,
    required this.show,
    required this.source,
    required this.yPos,
    this.replaceRoutes = false,
    this.isBlockbusterShow = false,
    this.isUpcomingBlockbusterShow = false,
    this.timeLeft = 0,
    this.onTimerEnd,
    this.properties,
    this.parentId,
    this.parentEntityType,
  });

  @override
  Widget build(BuildContext context) {
    return DashAnalytics(
      data: AnalyticsData(
        source: source,
        yPos: yPos,
        id: show.id,
        parentEntityType: parentEntityType,
        parentId: parentId,
        properties: {
          ...properties ?? {},
        },
      ),
      child: Builder(
        builder: (context) {
          return DashTouchable(
            enableImpressionTracking: true,
            onTap: () {
              context.pushNamed(
                'reel',
                pathParameters: {'id': show.id},
                queryParameters: {
                  RouteQueryParams.source.name: Position.showEndCrosswalk.name,
                  ...?DashAnalytics.of(context)?.eventData,
                },
              );
            },
            name: AnalyticsEvent.showOpen,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 100,
                    height: 125,
                    clipBehavior: Clip.hardEdge,
                    decoration: const BoxDecoration(
                      borderRadius: BorderRadius.all(
                        Radius.circular(AppBorder.s),
                      ),
                    ),
                    child: DashImpression(
                      child: DashCachedImage(
                        imageUrl: show.image(ShowMetadataType.thumbnail4X5),
                        needsResize: true,
                        width: 100,
                        resizeWidth: 100,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.m),
                  Flexible(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          show.name,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.body1,
                          maxLines: 2,
                        ),
                        Text(
                          show.genres.join(', '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.body3.copyWith(color: AppColor.gray2),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
