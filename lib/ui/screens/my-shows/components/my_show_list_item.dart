import 'package:analytics/analytics.dart';
import 'package:analytics/models/analytics_data.dart';
import 'package:component_library/component_library.dart';
import 'package:core/components/dash_cached_image.dart';
import 'package:core/models/entity.dart';
import 'package:core/models/show_extension.dart';
import 'package:core/models/show_metadata.dart';
import 'package:core/models/show_user_history.dart';
import 'package:core/models/user_reaction.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:reels/bloc/user_reaction_bloc/user_reaction_bloc.dart';
import 'package:reels/ui/components/reel_actions.dart';
import 'package:reels/ui/screens/my-shows/components/my_show_item_description.dart';

import '../../../../config/constants/router_query_params.dart';
import '../../../../models/enums/positions.dart';

class MyShowListItem extends StatelessWidget {
  final ShowUserHistory showUserHistory;

  const MyShowListItem({super.key, required this.showUserHistory});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UserReactionBloc, UserReactionState>(
      builder: (BuildContext context, UserReactionState userReactionState) {
        final isBookmarked = context
            .read<UserReactionBloc>()
            .isReacted(entityId: showUserHistory.show.id, entityType: EntityType.show, reaction: Reaction.bookmark);
        return DashAnalytics(
          data: AnalyticsData(
            id: showUserHistory.show.id,
            source: Position.myShowsScreen,
            properties: {
              AnalyticsTrackingProperties.sourceShowId.name: showUserHistory.show.id,
            },
          ),
          child: Builder(builder: (context) {
            return DashTouchable(
              name: AnalyticsEvent.continueWatching,
              onTap: () {
                context.pushNamed(
                  'reel',
                  pathParameters: {
                    'id': showUserHistory.show.id,
                  },
                  queryParameters: {
                    RouteQueryParams.source.name: Position.myShowsScreen.name,
                  },
                );
              },
              child: Container(
                padding: EdgeInsets.only(top: AppSpacing.m),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppBorder.s),
                      ),
                      clipBehavior: Clip.hardEdge,
                      child: DashCachedImage(
                        imageUrl: showUserHistory.show.image(ShowMetadataType.thumbnail4X5),
                        width: 100,
                        height: 125,
                      ),
                    ),
                    MyShowItemDescription(
                      showUserHistory: showUserHistory,
                    ),
                    Container(
                      alignment: Alignment.topCenter,
                      child: ReelAction(
                        onTap: () {
                          context.read<UserReactionBloc>().toggleReaction(
                                entityId: showUserHistory.show.id,
                                entityType: EntityType.show,
                                reaction: Reaction.bookmark,
                              );
                        },
                        svg: 'assets/svg/bookmarks-outline.svg',
                        activeSvg: 'assets/svg/bookmarks-filled.svg',
                        label: '',
                        name: AnalyticsEvent.bookmarks,
                        isActive: isBookmarked,
                        showLabel: false,
                        size: 24,
                        padding: EdgeInsets.only(bottom: AppSpacing.m),
                        data: {
                          AnalyticsTrackingProperties.isBookmarked.name: !isBookmarked,
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
