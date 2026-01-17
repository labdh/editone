import 'package:analytics/enums/analytics_enum.dart';
import 'package:analytics/models/analytics_data.dart';
import 'package:component_library/component_library.dart';
import 'package:core/components/dash_cached_image.dart';
import 'package:core/models/show.dart';
import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/constants/router_query_params.dart';
import '../../../../models/enums/positions.dart';

class CrosswalkShowCard extends StatelessWidget {
  final Show show;

  const CrosswalkShowCard({
    super.key,
    required this.show,
  });

  @override
  Widget build(BuildContext context) {
    return DashTouchable(
      name: AnalyticsEvent.showOpen,
      onTap: () {
        context.pushNamed(
          'reel',
          pathParameters: {
            'id': show.id,
          },
          queryParameters: {
            RouteQueryParams.source.name: Position.showEndCrosswalk.name,
            ...?DashAnalytics.of(context)?.eventData
          },
        );
      },
      child: Padding(
        padding: const EdgeInsets.all(
          AppSpacing.xs,
        ),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(
                AppBorder.m,
              ),
              child: DashCachedImage(
                imageUrl: show.thumbnailUrl,
              ),
            ),
            const SizedBox(
              height: AppSpacing.s,
            ),
            Text(
              show.name,
              style: AppText.body3.copyWith(
                color: AppColor.gray1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
