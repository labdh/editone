import 'package:analytics/analytics.dart';
import 'package:component_library/component_library.dart';
import 'package:core/constants/static_links.dart';
import 'package:core/models/base_enum.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:reels/ui/base/base_page.dart';
import 'package:reels/ui/screens/profile/state/profile_state.dart';
import 'package:reels/ui/screens/profile/widgets/profile_divider.dart';
import 'package:reels/ui/screens/profile/widgets/profile_header.dart';
import 'package:reels/ui/screens/profile/widgets/subscription/subscription_section.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../models/enums/positions.dart';

class ProfileScreen extends BasePage {
  const ProfileScreen({
    super.key,
  });

  @override
  ProfileScreenState createState() => ProfileScreenState();
}

class ProfileScreenState extends BaseState<ProfileScreen> with BasicPage {
  @override
  BaseEnum screenName() => Position.profileScreen;

  Future<void> openUrl(Uri link) async {
    if (await canLaunchUrl(link)) {
      await launchUrl(link, mode: LaunchMode.externalApplication);
    } else {
      showDashSnackBar(
        context: context,
        message: 'Could not complete the action. Please try again',
      );
    }
  }

  String? encodeQueryParameters(Map<String, String> params) {
    return params.entries
        .map((MapEntry<String, String> e) => '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
        .join('&');
  }

  @override
  Widget pageBody() {
    return ChangeNotifierProvider(
      create: (context) => ProfileState(),
      child: Builder(builder: (context) {
        final profileState = Provider.of<ProfileState>(context);
        return ColoredBox(
          color: AppColor.black1,
          child: SafeArea(
            top: true,
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.m,
                vertical: AppSpacing.m,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: AppSpacing.xs),
                  ProfileHeader(),
                  Container(
                    margin: EdgeInsets.symmetric(vertical: AppSpacing.l),
                    child: ProfileDivider(),
                  ),
                  // WalletSection(),
                  // SizedBox(height: AppSpacing.l * 2),
                  SubscriptionSection(),
                  if (profileState.isLoggedIn) ...[
                    // SizedBox(
                    //   height: 24,
                    //   child: DashTouchable(
                    //     onTap: () {},
                    //     name: AnalyticsEvent.verifyAccount,
                    //     child: Row(
                    //       children: [
                    //         SvgPicture.asset(
                    //           'assets/svg/profile/verify_account_icon.svg',
                    //         ),
                    //         SizedBox(width: AppSpacing.m),
                    //         Text(
                    //           'Verify Account',
                    //           style: AppText.body1,
                    //         ),
                    //       ],
                    //     ),
                    //   ),
                    // ),
                    // SizedBox(height: AppSpacing.l),
                    // ProfileDivider(),
                    // SizedBox(height: AppSpacing.l),
                  ],
                  // SizedBox(
                  //   height: 24,
                  //   child: DashTouchable(
                  //     onTap: () {},
                  //     name: AnalyticsEvent.earnRewards,
                  //     child: Row(
                  //       children: [
                  //         SvgPicture.asset(
                  //           'assets/svg/profile/reward_icon.svg',
                  //         ),
                  //         SizedBox(width: AppSpacing.m),
                  //         Text(
                  //           'Earn Rewards',
                  //           style: AppText.body1,
                  //         ),
                  //       ],
                  //     ),
                  //   ),
                  // ),
                  // SizedBox(height: AppSpacing.l),
                  // ProfileDivider(),
                  // SizedBox(height: AppSpacing.l),
                  //  if (profileState.isLoggedIn) ...[
                  //    SizedBox(
                  //      height: 78,
                  //      child: DashTouchable(
                  //        onTap: () {},
                  //        name: AnalyticsEvent.earnRewards,
                  //        child: Row(
                  //          crossAxisAlignment: CrossAxisAlignment.start,
                  //          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  //          children: [
                  //            Row(
                  //              crossAxisAlignment: CrossAxisAlignment.start,
                  //              children: [
                  //                SvgPicture.asset(
                  //                  'assets/svg/profile/auto_unlock_icon.svg',
                  //                ),
                  //                SizedBox(width: AppSpacing.m),
                  //                SizedBox(
                  //                  width: 240,
                  //                  child: Column(
                  //                    mainAxisAlignment: MainAxisAlignment.start,
                  //                    crossAxisAlignment:
                  //                        CrossAxisAlignment.start,
                  //                    children: [
                  //                      Text(
                  //                        'Auto Unlock',
                  //                        style: AppText.body1,
                  //                      ),
                  //                      Text(
                  //                        'Unlock episodes hassle-free! Dashcash auto-deducts for each new episode.',
                  //                        maxLines: 3,
                  //                        softWrap: true,
                  //                        style: AppText.body3
                  //                            .copyWith(color: AppColor.gray1),
                  //                      )
                  //                    ],
                  //                  ),
                  //                ),
                  //              ],
                  //            ),
                  //            CupertinoSwitch(
                  //              value: true,
                  //              activeTrackColor: AppColor.primary,
                  //              onChanged: (bool value) {},
                  //            ),
                  //          ],
                  //        ),
                  //      ),
                  //    ),
                  //    ProfileDivider(),
                  //    SizedBox(height: AppSpacing.l),
                  //  ],
                  SizedBox(
                    height: AppSpacing.l,
                  ),
                  SizedBox(
                    height: 24,
                    child: DashTouchable(
                      onTap: () {
                        context.pushNamed('settings');
                        // print('Settings');
                      },
                      name: AnalyticsEvent.settings,
                      child: Row(
                        children: [
                          SvgPicture.asset(
                            'assets/svg/profile/settings_icon.svg',
                          ),
                          SizedBox(width: AppSpacing.m),
                          Text(
                            'Settings',
                            style: AppText.body1,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: AppSpacing.l * 2),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'DASHVERSE',
                        style: AppText.body3.copyWith(
                          color: AppColor.gray1,
                        ),
                      ),
                      if (profileState.packageInfo != null)
                        Text(
                          'App version v ${profileState.packageInfo?.version} + ${profileState.packageInfo?.buildNumber}',
                          style: AppText.body3.copyWith(
                            color: AppColor.gray1,
                          ),
                        ),
                      SizedBox(height: AppSpacing.xs),
                      DashTouchable(
                        onTap: () {
                          openUrl(
                            Uri(
                              scheme: 'mailto',
                              path: supportEmail,
                              query: encodeQueryParameters(
                                <String, String>{
                                  'subject':
                                      'App Feedback - App v${profileState.packageInfo?.version} + ${profileState.packageInfo?.buildNumber}',
                                  'body':
                                      'Please share your feedback here.\n\nThank you for using our app\nUser Id: ${FirebaseAuth.instance.currentUser?.uid}!',
                                },
                              ),
                            ),
                          );
                        },
                        name: AnalyticsEvent.reportABug,
                        child: Text(
                          'Report a bug here',
                          style: AppText.body3.copyWith(
                            color: AppColor.primary,
                          ),
                        ),
                      )
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}
