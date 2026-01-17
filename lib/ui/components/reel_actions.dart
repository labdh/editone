import 'package:analytics/analytics.dart';
import 'package:component_library/component_library.dart';
import 'package:core/models/entity.dart';
import 'package:core/models/user_reaction.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:reels/bloc/user_reaction_bloc/user_reaction_bloc.dart';

class ReelActions extends StatefulWidget {
  final PageController pageController;
  final Function onLike;
  final Function onBookmark;
  final Function onList;
  final Function onShare;
  final EntityType likeEntityType;
  final String likeEntityId;
  final EntityType bookmarkEntityType;
  final String bookmarkEntityId;
  final int likeCount;
  final int bookmarkCount;

  const ReelActions({
    super.key,
    required this.onLike,
    required this.pageController,
    required this.onBookmark,
    required this.onList,
    required this.onShare,
    required this.likeEntityType,
    required this.likeEntityId,
    required this.bookmarkEntityType,
    required this.bookmarkEntityId,
    required this.likeCount,
    required this.bookmarkCount,
  });

  @override
  State<ReelActions> createState() => _ReelActionsState();
}

class _ReelActionsState extends State<ReelActions> {
  bool isFirstTimeBuild = true;
  bool isInitiallyLiked = false;
  bool isInitiallyBookmarked = false;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UserReactionBloc, UserReactionState>(builder: (context, state) {
      bool isLiked = false;
      bool isBookmarked = false;
      if (state is UserReactionLoadedState) {
        isLiked = state.userReactions.any((element) =>
            element.entityType == widget.likeEntityType &&
            element.entityId == widget.likeEntityId &&
            element.reaction == Reaction.like);
        isBookmarked = state.userReactions.any((element) =>
            element.entityType == widget.bookmarkEntityType &&
            element.entityId == widget.bookmarkEntityId &&
            element.reaction == Reaction.bookmark);
      } else if (state is UserReactionLoadingState) {
        isLiked = state.userReactions.any((element) =>
            element.entityType == widget.likeEntityType &&
            element.entityId == widget.likeEntityId &&
            element.reaction == Reaction.like);
        isBookmarked = state.userReactions.any((element) =>
            element.entityType == widget.bookmarkEntityType &&
            element.entityId == widget.bookmarkEntityId &&
            element.reaction == Reaction.bookmark);
      }
      if (isFirstTimeBuild) {
        isFirstTimeBuild = false;
        isInitiallyLiked = isLiked;
        isInitiallyBookmarked = isBookmarked;
      }

      int currLikeCount = widget.likeCount + (isLiked ? 1 : 0) - (isInitiallyLiked ? 1 : 0);
      int currBookmarkCount = widget.bookmarkCount + (isBookmarked ? 1 : 0) - (isInitiallyBookmarked ? 1 : 0);
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.xs),
        child: Column(
          children: [
            ReelAction(
              onTap: () {
                widget.onLike();
              },
              data: {
                AnalyticsTrackingProperties.isLiked.name: !isLiked,
              },
              svg: 'assets/svg/heart-outline.svg',
              activeSvg: 'assets/svg/heart-filled.svg',
              label: currLikeCount > 0 ? currLikeCount.toString() : '',
              name: AnalyticsEvent.like,
              isActive: isLiked,
            ),
            ReelAction(
              onTap: () {
                widget.onBookmark();
              },
              svg: 'assets/svg/bookmarks-outline.svg',
              activeSvg: 'assets/svg/bookmarks-filled.svg',
              label: currBookmarkCount > 0 ? currBookmarkCount.toString() : '',
              name: AnalyticsEvent.bookmarks,
              isActive: isBookmarked,
              data: {
                AnalyticsTrackingProperties.isBookmarked.name: !isBookmarked,
              },
            ),
            ReelAction(
              onTap: () => widget.onList(),
              svg: 'assets/svg/layers-outline.svg',
              label: 'List',
              name: AnalyticsEvent.reelsList,
            ),
            ReelAction(
              //TODO: Fix share via appsflyer
              onTap: () => widget.onShare(),
              svg: 'assets/svg/share-outline.svg',
              label: 'Share',
              name: AnalyticsEvent.share,
            ),
          ],
        ),
      );
    });
  }
}

class ReelAction extends StatefulWidget {
  final Function onTap;
  final String svg;
  final String? activeSvg;
  final String? label;
  final AnalyticsEvent name;
  final EdgeInsets? padding;
  final bool isActive;
  final bool showLabel;
  final double size;
  final Map<String, dynamic>? data;

  const ReelAction({
    super.key,
    required this.onTap,
    required this.svg,
    required this.name,
    this.label,
    this.padding,
    this.activeSvg,
    this.isActive = false,
    this.data,
    this.size = 31,
    this.showLabel = true,
  }) : assert(
          label != null || !showLabel,
          'Either label should be non empty or showLabel should be false',
        );

  @override
  State<ReelAction> createState() => _ReelActionState();
}

class _ReelActionState extends State<ReelAction> {
  @override
  Widget build(BuildContext context) {
    return DashTouchable(
      data: widget.data,
      name: widget.name,
      onTap: () {
        widget.onTap();
      },
      child: Container(
        width: 50,
        padding: widget.padding ?? EdgeInsets.zero,
        child: Column(
          children: [
            if (!widget.isActive || widget.activeSvg == null)
              SvgPicture.asset(
                widget.svg,
                width: widget.size,
                height: widget.size,
              )
            else
              SvgPicture.asset(
                widget.activeSvg!,
                width: widget.size,
                height: widget.size,
              ),
            if (widget.showLabel)
              SizedBox(
                height: AppSpacing.xxs,
              ),
            if (widget.showLabel) Text(widget.label!, style: AppText.tags2),
            if (widget.showLabel)
              SizedBox(
                height: AppSpacing.l,
              ),
          ],
        ),
      ),
    );
  }
}
