import 'package:analytics/enums/analytics_enum.dart';
import 'package:component_library/component_library.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:reels/ui/screens/profile/widgets/profile_divider.dart';

class SubscriptionBottomSheet extends StatelessWidget {
  const SubscriptionBottomSheet({
    super.key,
    required this.expiration,
    required this.openStorePage,
  });

  final DateTime? expiration;
  final Function openStorePage;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.m),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Image.asset(
                'assets/images/vip_membership_diamond.png',
                width: 55,
                height: 50,
              ),
              DashTouchable(
                onTap: () {
                  Navigator.pop(context);
                },
                name: AnalyticsEvent.closeButton,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    SvgPicture.asset(
                      'assets/svg/close_button.svg',
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(
            height: AppSpacing.m,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "VIP Membership",
                    style: AppText.body1,
                  ),
                  Text(
                    "Renews on ${expiration?.day.toString()} ${DateFormat.MMM().format(expiration!)}",
                    style: AppText.body3.copyWith(color: AppColor.gray1),
                  )
                ],
              ),
              Container(
                width: 53,
                height: 19,
                decoration: BoxDecoration(
                  color: Color(0xFF3766FF),
                  borderRadius: BorderRadius.circular(AppBorder.xxl),
                ),
                child: Center(
                  child: Text(
                    "ACTIVE",
                    style: AppText.tags2,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(
            height: AppSpacing.l,
          ),
          ProfileDivider(),
          SizedBox(
            height: AppSpacing.l,
          ),
          DashTouchable(
            onTap: () {
              openStorePage();
            },
            name: AnalyticsEvent.viewTransactions,
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: AppColor.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppSpacing.s),
              ),
              child: Center(
                child: Text(
                  'Manage Subscription',
                  style: AppText.heading3.copyWith(
                    color: AppColor.primary,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            height: AppSpacing.xs,
          ),
        ],
      ),
    );
  }
}
