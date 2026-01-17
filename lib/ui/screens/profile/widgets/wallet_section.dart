import 'package:analytics/enums/analytics_enum.dart';
import 'package:component_library/component_library.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:reels/ui/screens/profile/state/profile_state.dart';

class WalletSection extends StatefulWidget {
  const WalletSection({super.key});

  @override
  State<WalletSection> createState() => _WalletSectionState();
}

class _WalletSectionState extends State<WalletSection> {
  @override
  Widget build(BuildContext context) {
    final profileState = context.watch<ProfileState>();

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'My Wallet',
              style: AppText.heading2,
            ),
            DashTouchable(
              onTap: () {
                if (!profileState.isLoggedIn) {
                  return;
                }

                context.pushNamed('history');
              },
              name: AnalyticsEvent.walletHistory,
              child: Text(
                'History',
                style: AppText.body1.copyWith(
                  color: profileState.isLoggedIn ? AppColor.primary : AppColor.baseGray,
                ),
              ),
            ),
          ],
        ),
        SizedBox(
          height: AppSpacing.l,
        ),
        DashTouchable(
          name: AnalyticsEvent.temp,
          animate: false,
          onTap: () {
            context.pushNamed('wallet');
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                flex: 1,
                fit: FlexFit.tight,
                child: Container(
                  padding: EdgeInsets.all(AppSpacing.m),
                  decoration: BoxDecoration(
                    color: AppColor.black2,
                    borderRadius: BorderRadius.circular(AppSpacing.s),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '0',
                        style: AppText.heading1,
                      ),
                      Text(
                        'DASHCASH BALANCE',
                        style: AppText.body3.copyWith(
                          color: AppColor.gray1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(
                width: AppSpacing.m,
              ),
              Flexible(
                flex: 1,
                fit: FlexFit.tight,
                child: Container(
                  padding: EdgeInsets.all(AppSpacing.m),
                  decoration: BoxDecoration(color: AppColor.black2, borderRadius: BorderRadius.circular(AppSpacing.s)),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '0',
                        style: AppText.heading1,
                      ),
                      Text(
                        'REWARD',
                        style: AppText.body3.copyWith(
                          color: AppColor.gray1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: AppSpacing.m),
        DashTouchable(
          onTap: () {},
          name: AnalyticsEvent.purchaseDashCash,
          child: Container(
            height: 48,
            decoration: BoxDecoration(
              color: profileState.isLoggedIn ? AppColor.primary : AppColor.baseGray,
              borderRadius: BorderRadius.circular(AppSpacing.s),
            ),
            child: Center(
              child: Text(
                'Fill up Dashcash',
                style: AppText.heading3.copyWith(
                  color: profileState.isLoggedIn ? AppColor.baseWhite : AppColor.gray1,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
