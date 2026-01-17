import 'dart:io';

import 'package:analytics/analytics.dart';
import 'package:app_settings/app_settings.dart';
import 'package:component_library/component_library.dart';
import 'package:core/constants/app_variable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_flavor/flutter_flavor.dart';
import 'package:intl/intl.dart';
import 'package:reels/bloc/subscription_bloc/subscription_cubit.dart';
import 'package:reels/ui/screens/profile/widgets/subscription/subscription_bottom_sheet.dart';
import 'package:reels/utils/app_utils.dart';
import 'package:url_launcher/url_launcher.dart';

class ActiveSubscriptionInfo extends StatefulWidget {
  const ActiveSubscriptionInfo({super.key});

  @override
  State<ActiveSubscriptionInfo> createState() => _ActiveSubscriptionInfoState();
}

class _ActiveSubscriptionInfoState extends State<ActiveSubscriptionInfo> {
  Future<void> openStorePage() async {
    if (Platform.isAndroid) {
      final packageName = FlavorConfig.instance.variables[AppVariable.packageName.name] as String;
      final launched = await launchUrl(
        Uri.parse(
          'https://play.google.com/store/account/subscriptions?package=${packageName}',
        ),
      );
      if (launched) await onAppResume();
    } else if (Platform.isIOS) {
      await AppSettings.openAppSettings(type: AppSettingsType.subscriptions);
    }

    if (!context.mounted) return;

    showDashSnackBar(
      message: 'Subscription changes may take up to 30 minutes to update.',
      context: context,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SubscriptionCubit, SubscriptionState>(builder: (context, subscriptionState) {
      final expiration = DateTime.tryParse(subscriptionState.customerInfo?.latestExpirationDate ?? "");
      return DashTouchable(
        name: AnalyticsEvent.subscriptionInfo,
        onTap: () async {
          showDashBottomSheet(
            useRootNavigator: false,
            context: context,
            child: SubscriptionBottomSheet(
              expiration: expiration,
              openStorePage: openStorePage,
            ),
          );
        },
        child: Container(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Image.asset(
                    'assets/images/vip_membership_diamond.png',
                    width: 30,
                    height: 28,
                  ),
                  SizedBox(
                    width: AppSpacing.xs,
                  ),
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
        ),
      );
    });
  }
}
