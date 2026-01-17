import 'package:analytics/components/dash_impression.dart';
import 'package:analytics/enums/analytics_entity_type.dart';
import 'package:analytics/enums/analytics_enum.dart';
import 'package:analytics/models/analytics_data.dart';
import 'package:component_library/component_library.dart';
import 'package:core/components/dash_cached_image.dart';
import 'package:core/models/layout.dart';
import 'package:core/models/show.dart';
import 'package:core/models/show_extension.dart';
import 'package:core/models/show_metadata.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:reels/config/constants/router_query_params.dart';

class ShowCardVertical extends StatelessWidget {
  const ShowCardVertical({
    super.key,
    required this.show,
    this.sourceShow,
    this.xPos,
    this.yPos,
    required this.type,
    this.width = 110,
    this.autoStartPadding = true,
    this.nameVisible = false,
    this.nameStyle = AppText.label1,
    this.isLastItem = false,
  });

  final Show show;
  final Show? sourceShow;
  final int? xPos;
  final int? yPos;
  final LayoutSubsectionName type;
  final int width;
  final bool nameVisible;
  final bool autoStartPadding;
  final TextStyle nameStyle;
  final bool isLastItem;

  @override
  Widget build(BuildContext context) {
    Widget tagWidget = Container();
    return DashAnalytics(
      data: AnalyticsData(
        id: show.id,
        source: type,
        xPos: xPos,
        yPos: yPos,
        parentId: sourceShow?.id,
        parentEntityType: sourceShow != null ? AnalyticsEntityType.show : null,
        properties: sourceShow != null
            ? {
                AnalyticsTrackingProperties.sourceShowId.name: sourceShow!.id,
              }
            : {},
      ),
      child: Builder(builder: (context) {
        return Container(
          margin: EdgeInsets.only(
            right: isLastItem ? AppSpacing.m : AppSpacing.xxs,
          ),
          width: width.toDouble(),
          child: DashTouchable(
            semanticLabel: show.name,
            enableImpressionTracking: true,
            onTap: () {
              context.pushNamed(
                'reel',
                pathParameters: {
                  'id': show.id,
                },
                queryParameters: {
                  RouteQueryParams.source.name: type.name,
                  RouteQueryParams.xPos.name: xPos.toString(),
                  RouteQueryParams.yPos.name: yPos.toString(),
                },
              );
            },
            name: AnalyticsEvent.showOpen,
            child: SizedBox(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColor.black2, width: 1),
                          borderRadius: BorderRadius.circular(
                            AppBorder.xs,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(
                            AppBorder.xs,
                          ),
                          child: Stack(
                            children: [
                              DashImpression(
                                key: Key('${type.name}_$xPos'),
                                child: Container(
                                  width: width.toDouble(),
                                  height: (width * 1.6).toDouble(),
                                  child: DashCachedImage(
                                    width: width.toDouble(),
                                    resizeWidth: width.toDouble(),
                                    imageUrl: show.image(ShowMetadataType.thumbnail5X8),
                                    fit: BoxFit.fill,
                                    needsResize: true,
                                  ),
                                ),
                              ),
                              tagWidget
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (nameVisible)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        show.name,
                        style: nameStyle,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 2,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}
