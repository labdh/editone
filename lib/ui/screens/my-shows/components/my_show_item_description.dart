import 'package:component_library/component_library.dart';
import 'package:core/models/show_user_history.dart';
import 'package:flutter/cupertino.dart';
import 'package:reels/ui/screens/my-shows/components/show_progress_indicator.dart';

class MyShowItemDescription extends StatelessWidget {
  final ShowUserHistory showUserHistory;

  const MyShowItemDescription({
    super.key,
    required this.showUserHistory,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              showUserHistory.show.name,
              style: AppText.body1,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              softWrap: true,
            ),
            Text(
              showUserHistory.show.genres.join(', '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.body3.copyWith(color: AppColor.gray2),
            ),
            SizedBox(height: AppSpacing.xs),
            ShowProgressIndicator(
              currentEpisode: showUserHistory.maxWatchedReelSequence,
              totalEpisodes: showUserHistory.totalReels,
            ),
          ],
        ),
      ),
    );
  }
}
