import 'package:analytics/enums/analytics_entity_type.dart';
import 'package:analytics/models/analytics_data.dart';
import 'package:component_library/component_library.dart';
import 'package:core/models/entity.dart';
import 'package:core/models/show.dart';
import 'package:core/repositories/shows_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../models/enums/positions.dart';
import 'crosswalk_show_card.dart';

//TODO: Get Actual Recommended Crosswalk
class ShowEndCrosswalk extends StatelessWidget {
  final Show baseShow;

  const ShowEndCrosswalk({
    super.key,
    required this.baseShow,
  });

  @override
  Widget build(BuildContext context) {
    final shows = ShowRepository().getShowByClassifier(classifiers: '{}');

    return FutureBuilder<List<Show>>(
      future: shows,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Container();
        }

        final shows = snapshot.data!;

        if (shows.isEmpty) return Container();

        return Column(
          children: [
            SvgPicture.asset(
              'assets/svg/crosswalk-top-border.svg',
              width: MediaQuery.sizeOf(context).width,
              color: AppColor.baseBlack,
            ),
            Container(
              color: AppColor.baseBlack,
              child: Column(
                children: [
                  const SizedBox(
                    height: AppSpacing.xxxl,
                  ),
                  Text(
                    "Handpicked shows for you",
                    style: AppText.heading2,
                  ),
                  const SizedBox(
                    height: AppSpacing.m,
                  ),
                  SizedBox(
                    height: MediaQuery.sizeOf(context).height * 0.30,
                    child: ListView.builder(
                      physics: const PageScrollPhysics(),
                      itemCount: shows.length,
                      scrollDirection: Axis.horizontal,
                      itemExtent: MediaQuery.sizeOf(context).width * 0.30,
                      itemBuilder: (BuildContext context, int index) {
                        return DashAnalytics(
                          data: AnalyticsData(
                            id: shows[index].id,
                            source: Position.showEndCrosswalk,
                            parentEntityType: AnalyticsEntityType.show,
                            entityType: EntityType.show,
                            parentId: baseShow.id,
                          ),
                          child: Builder(
                            builder: (context) {
                              return CrosswalkShowCard(
                                show: shows[index],
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
