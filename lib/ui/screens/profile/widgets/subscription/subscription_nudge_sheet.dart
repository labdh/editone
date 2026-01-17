import 'package:analytics/enums/analytics_enum.dart';
import 'package:authentication/authentication.dart';
import 'package:component_library/component_library.dart';
import 'package:core/logger.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:reels/bloc/subscription_bloc/subscription_cubit.dart';

class SubscriptionNudgeSheet extends StatefulWidget {
  const SubscriptionNudgeSheet({super.key, required this.onDismiss});

  final Function onDismiss;

  @override
  State<SubscriptionNudgeSheet> createState() => _SubscriptionNudgeSheetState();
}

class _SubscriptionNudgeSheetState extends State<SubscriptionNudgeSheet> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SubscriptionCubit, SubscriptionState>(builder: (context, subscriptionState) {
      return Stack(
        children: [
          SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.4,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Image.asset(
                  'assets/images/subscription_nudge_background.png',
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    DashTouchable(
                      onTap: () {
                        try {
                          widget.onDismiss();
                        } catch (e) {
                          logger.e(e);
                        }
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
                RichText(
                  text: TextSpan(children: [
                    TextSpan(
                      text: 'Watch',
                      style: AppText.display,
                    ),
                    TextSpan(
                      text: ' Your Favourite Shows',
                      style: AppText.display.copyWith(color: AppColor.gray1),
                    ),
                    TextSpan(
                      text: ' Ad-Free',
                      style: AppText.display,
                    )
                  ]),
                ),
                SizedBox(
                  height: AppSpacing.xxs,
                ),
                Text(
                  'Anywhere, Anytime',
                  style: AppText.heading2.copyWith(color: AppColor.gray1),
                ),
                SizedBox(
                  height: AppSpacing.xxl * 4,
                ),
                Container(
                  width: MediaQuery.sizeOf(context).width,
                  height: 170,
                  clipBehavior: Clip.hardEdge,
                  margin: EdgeInsets.only(bottom: AppSpacing.m),
                  decoration: BoxDecoration(
                      color: AppColor.black1,
                      borderRadius: BorderRadius.circular(AppBorder.m),
                      border: Border.all(color: Color(0x99464E6D))),
                  child: Stack(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          image: DecorationImage(
                            image: Image.asset('assets/images/subscription_card_background.png').image,
                            fit: BoxFit.fill,
                          ),
                          borderRadius: BorderRadius.circular(AppBorder.m),
                          // shape: OvalBorder(),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.m),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Image.asset(
                                      'assets/images/vip_membership_diamond.png',
                                      width: 30,
                                      height: 28,
                                    ),
                                    SizedBox(
                                      width: AppSpacing.s,
                                    ),
                                    Text(
                                      'VIP Membership',
                                      style: AppText.body1.copyWith(
                                        height: 1,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(
                                  height: AppSpacing.xl,
                                ),
                                Container(
                                  margin: EdgeInsets.only(left: AppSpacing.xxxl),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.start,
                                        children: [
                                          SvgPicture.asset('assets/svg/profile/checkmark.svg'),
                                          SizedBox(
                                            width: AppSpacing.s,
                                          ),
                                          Text(
                                            'Ad-free',
                                            style: AppText.body3.copyWith(
                                              color: AppColor.gray1,
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(
                                        height: AppSpacing.xs,
                                      ),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.start,
                                        children: [
                                          SvgPicture.asset('assets/svg/profile/checkmark.svg'),
                                          SizedBox(
                                            width: AppSpacing.s,
                                          ),
                                          Text(
                                            'Unlimited Shows',
                                            style: AppText.body3.copyWith(
                                              color: AppColor.gray1,
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(
                                        height: AppSpacing.xs,
                                      ),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.start,
                                        children: [
                                          SvgPicture.asset('assets/svg/profile/checkmark.svg'),
                                          SizedBox(
                                            width: AppSpacing.s,
                                          ),
                                          Text(
                                            'HD quality',
                                            style: AppText.body3.copyWith(
                                              color: AppColor.gray1,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Column(
                                  children: [
                                    Text(
                                      subscriptionState.products[0].priceString,
                                      style: AppText.heading3,
                                    ),
                                    Text(
                                      subscriptionState.products[0].subscriptionPeriod == "P1M" ? "Monthly" : "",
                                      style: AppText.body4,
                                    )
                                  ],
                                )
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: AppSpacing.xxl,
                ),
                DashTouchable(
                  onTap: () {
                    if (FirebaseAuth.instance.currentUser?.isAnonymous ?? true) {
                      showModalBottomSheet<Widget>(
                        context: context,
                        useRootNavigator: true,
                        isDismissible: true,
                        isScrollControlled: true,
                        builder: (context) => LoginPrompt(),
                      );
                      return;
                    }
                    context.read<SubscriptionCubit>().purchase(subscriptionState.products[0], onSuccess: () {
                      widget.onDismiss();
                      Navigator.pop(context);
                    }, onFailure: () {});
                  },
                  name: AnalyticsEvent.initiateCheckout,
                  data: {},
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColor.primary,
                      borderRadius: BorderRadius.circular(AppSpacing.s),
                    ),
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            'Get VIP Membership ',
                            style: AppText.heading3,
                          ),
                          SvgPicture.asset(
                            'assets/svg/profile/arrow_right.svg',
                            height: 16,
                            width: 16,
                          )
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: AppSpacing.l,
                )
              ],
            ),
          ),
        ],
      );
    });
  }
}
