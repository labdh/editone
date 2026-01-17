import 'package:analytics/analytics.dart';
import 'package:component_library/component_library.dart';
import 'package:core/components/dash_cached_image.dart';
import 'package:core/models/show.dart';
import 'package:core/models/show_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:reels/ui/screens/reel/components/show_end_crosswalk.dart';

class ReelEnd extends StatelessWidget {
  final Show show;

  const ReelEnd({super.key, required this.show});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColor.baseBlack,
      child: Stack(
        children: [
          Stack(
            children: [
              DashCachedImage(
                height: MediaQuery.sizeOf(context).height * 2 / 3,
                width: MediaQuery.sizeOf(context).width,
                fit: BoxFit.cover,
                imageUrl: show.thumbnail4x5 ?? show.thumbnailUrl,
              ),
              Container(
                height: MediaQuery.sizeOf(context).height * 2 / 3,
                width: MediaQuery.sizeOf(context).width,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      AppColor.baseBlack,
                      AppColor.baseBlack.withOpacity(0.0),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Container(
            color: AppColor.baseBlack.withOpacity(0.75),
            height: MediaQuery.sizeOf(context).height,
            width: MediaQuery.sizeOf(context).width,
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Spacer(),
                Center(
                  child: SvgPicture.asset(
                    'assets/svg/come-back-tomorrow.svg',
                    width: 120,
                  ),
                ),
                const SizedBox(
                  height: AppSpacing.xl,
                ),
                Text(
                  show.name,
                  style: AppText.body1,
                ),
                const SizedBox(
                  height: AppSpacing.xxs,
                ),
                Text(
                  //TODO: Fix this
                  'Next episode available tomorrow',
                  style: AppText.body2.copyWith(
                      color: AppColor.baseWhite.withValues(
                    alpha: 0.5,
                  )),
                ),
                const SizedBox(
                  height: AppSpacing.xl,
                ),
                SizedBox(
                  height: 36,
                  child: DashButton(
                    label: 'Remind Me',
                    onPressed: () {},
                    prefix: Icon(
                      Icons.notifications_none,
                      color: AppColor.baseWhite,
                    ),
                    padding: EdgeInsets.symmetric(
                      vertical: AppSpacing.none,
                      horizontal: AppSpacing.s,
                    ),
                    borderRadius: AppBorder.xxl,
                    textStyle: AppText.body1.copyWith(
                      color: AppColor.baseWhite,
                    ),
                    name: AnalyticsEvent.showEndRemindMe,
                  ),
                ),
                Spacer(),
                ShowEndCrosswalk(
                  baseShow: show,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
