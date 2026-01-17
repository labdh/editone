import 'package:analytics/analytics.dart';
import 'package:authentication/authentication.dart';
import 'package:component_library/component_library.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:reels/bloc/subscription_bloc/subscription_cubit.dart';

class SubscriptionCard extends StatefulWidget {
  const SubscriptionCard({super.key});

  @override
  State<SubscriptionCard> createState() => _SubscriptionCardState();
}

class _SubscriptionCardState extends State<SubscriptionCard> {
  @override
  void initState() {
    context.read<SubscriptionCubit>().load();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SubscriptionCubit, SubscriptionState>(
      builder: (context, subscriptionState) {
        if (subscriptionState.products.isEmpty) {
          return Container();
        }

        return DashTouchable(
          name: AnalyticsEvent.initiateCheckout,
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

            context.read<SubscriptionCubit>().purchase(subscriptionState.products[0]);
          },
          child: Container(
            width: MediaQuery.sizeOf(context).width,
            height: 170,
            clipBehavior: Clip.hardEdge,
            margin: EdgeInsets.only(bottom: AppSpacing.m),
            decoration: BoxDecoration(
              color: AppColor.black1,
              borderRadius: BorderRadius.circular(AppBorder.m),
              border: Border.all(
                color: Color(
                  0xFF2E3347,
                ),
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  top: -500,
                  left: -200,
                  child: Opacity(
                    opacity: 0.30,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.sizeOf(context).width * 2,
                        maxHeight: MediaQuery.sizeOf(context).height,
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppBorder.m),
                          gradient: RadialGradient(
                            radius: 0.5,
                            focal: Alignment.centerLeft,
                            stops: [
                              0.2,
                              0.3,
                              0.5,
                            ],
                            colors: [
                              Color(0xFF3765FF),
                              Color(0xFF3765FF).withValues(alpha: 0.7),
                              AppColor.black1,
                            ],
                          ),
                          // shape: OvalBorder(),
                        ),
                      ),
                    ),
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
                                style: AppText.heading3,
                              ),
                            ],
                          ),
                          SizedBox(
                            height: AppSpacing.xl,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              SvgPicture.asset('assets/svg/profile/membership_feature.svg'),
                              SizedBox(
                                width: AppSpacing.s,
                              ),
                              Text(
                                'Ad-free',
                                style: AppText.body3,
                              ),
                            ],
                          ),
                          SizedBox(
                            height: AppSpacing.xs,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              SvgPicture.asset('assets/svg/profile/membership_feature.svg'),
                              SizedBox(
                                width: AppSpacing.s,
                              ),
                              Text(
                                'Unlimited Shows',
                                style: AppText.body3,
                              ),
                            ],
                          ),
                          SizedBox(
                            height: AppSpacing.xs,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              SvgPicture.asset('assets/svg/profile/membership_feature.svg'),
                              SizedBox(
                                width: AppSpacing.s,
                              ),
                              Text(
                                'HD quality',
                                style: AppText.body3,
                              ),
                            ],
                          ),
                        ],
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Column(
                            children: [
                              SizedBox(
                                height: AppSpacing.xxs,
                              ),
                              Text(
                                subscriptionState.products[0].priceString,
                                style: AppText.heading3.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(
                                height: AppSpacing.xxs,
                              ),
                              Text(
                                subscriptionState.products[0].subscriptionPeriod == "P1M" ? "Monthly" : "",
                                style: AppText.body4,
                              )
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              DashButton(
                                smallButton: true,
                                borderRadius: AppBorder.xxl,
                                label: "Get it now",
                                textStyle: AppText.body3.copyWith(height: 0),
                                suffix: SvgPicture.asset(
                                  "assets/svg/profile/arrow_right.svg",
                                ),
                                padding: EdgeInsets.symmetric(vertical: AppSpacing.xs, horizontal: AppSpacing.m),
                                onPressed: () {
                                  HapticFeedback.mediumImpact();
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

                                  context.read<SubscriptionCubit>().purchase(subscriptionState.products[0]);
                                },
                                name: AnalyticsEvent.initiateCheckout,
                              ),
                              SizedBox(
                                height: AppSpacing.xs,
                              ),
                              Text(
                                'Auto renew. Cancel anytime',
                                style: AppText.tags2.copyWith(color: AppColor.gray1, fontWeight: FontWeight.w400),
                              )
                            ],
                          )
                        ],
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }
}
