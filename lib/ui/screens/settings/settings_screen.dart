import 'package:analytics/enums/analytics_enum.dart';
import 'package:authentication/authentication.dart';
import 'package:component_library/component_library.dart';
import 'package:core/constants/static_links.dart';
import 'package:core/models/base_enum.dart';
import 'package:core/services/shared_preference_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:reels/ui/base/base_page.dart';
import 'package:reels/ui/screens/profile/widgets/profile_divider.dart';
import 'package:reels/ui/screens/settings/state/settings_state.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../models/enums/positions.dart';
import 'components/faq_widget.dart';
import 'components/rate_us_widget.dart';

class SettingsScreen extends BasePage {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends BaseState<SettingsScreen> with BasicPage {
  @override
  BaseEnum screenName() => Position.settingsScreen;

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
  void dispose() {
    super.dispose();
  }

  @override
  Widget pageBody() {
    return ChangeNotifierProvider(
      create: (context) => SettingsState(),
      child: Builder(
        builder: (context) {
          final settingsState = Provider.of<SettingsState>(context);
          return Scaffold(
            backgroundColor: AppColor.black1,
            appBar: AppBar(
              shadowColor: AppColor.black1,
              backgroundColor: AppColor.black1,
              leading: DashBackButton(
                onTap: () {
                  context.pop();
                },
              ),
            ),
            body: SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.m,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Settings',
                        style: AppText.display,
                      ),
                      SizedBox(height: AppSpacing.xl),
                      SizedBox(
                        height: 24,
                        child: DashTouchable(
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (context) => const RateUsWidget(),
                            );
                          },
                          name: AnalyticsEvent.rateUs,
                          child: Row(
                            children: [
                              SvgPicture.asset(
                                'assets/svg/profile/rate_us_icon.svg',
                              ),
                              SizedBox(width: AppSpacing.m),
                              Text(
                                'Rate Us',
                                style: AppText.body1,
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: AppSpacing.l),
                      ProfileDivider(),
                      SizedBox(height: AppSpacing.l),
                      SizedBox(
                        height: 24,
                        child: DashTouchable(
                          onTap: () {
                            openUrl(
                              Uri(
                                scheme: 'mailto',
                                path: supportEmail,
                                query: encodeQueryParameters(
                                  <String, String>{
                                    'subject':
                                        'App Feedback: v${settingsState.packageInfo?.version} - ${GetIt.instance.get<SharedPreferenceService>().getString(SharedPreferenceKey.countryCode)}',
                                    'body':
                                        'Please share your feedback here.\n\nThank you for using our app\nUser Id: ${FirebaseAuth.instance.currentUser?.uid}',
                                  },
                                ),
                              ),
                            );
                          },
                          name: AnalyticsEvent.contactUs,
                          child: Row(
                            children: [
                              SvgPicture.asset(
                                'assets/svg/profile/contact_us_icon.svg',
                              ),
                              SizedBox(width: AppSpacing.m),
                              Text(
                                'Contact Us',
                                style: AppText.body1,
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: AppSpacing.l),
                      ProfileDivider(),
                      SizedBox(height: AppSpacing.l),
                      SizedBox(
                        height: 24,
                        child: DashTouchable(
                          onTap: () {
                            showDashBottomSheet(
                              title: 'FAQs',
                              context: context,
                              isDismissible: true,
                              child: FaqWidget(),
                              showCloseButton: true,
                            );
                          },
                          name: AnalyticsEvent.faqs,
                          child: Row(
                            children: [
                              SvgPicture.asset(
                                'assets/svg/profile/faq_icon.svg',
                              ),
                              SizedBox(width: AppSpacing.m),
                              Text(
                                'FAQs',
                                style: AppText.body1,
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: AppSpacing.l),
                      ProfileDivider(),
                      SizedBox(height: AppSpacing.l),
                      SizedBox(
                        height: 24,
                        child: DashTouchable(
                          onTap: () {
                            openUrl(Uri.parse(termsAndConditionLink));
                          },
                          name: AnalyticsEvent.termsOfService,
                          child: Row(
                            children: [
                              SvgPicture.asset(
                                'assets/svg/profile/tos_icon.svg',
                              ),
                              SizedBox(width: AppSpacing.m),
                              Text(
                                'Terms of Service',
                                style: AppText.body1,
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: AppSpacing.l),
                      ProfileDivider(),
                      SizedBox(height: AppSpacing.l),
                      SizedBox(
                        height: 24,
                        child: DashTouchable(
                          onTap: () {
                            openUrl(Uri.parse(privacyPolicyLink));
                          },
                          name: AnalyticsEvent.privacyPolicy,
                          child: Row(
                            children: [
                              SvgPicture.asset(
                                'assets/svg/profile/privacy_policy_icon.svg',
                              ),
                              SizedBox(width: AppSpacing.m),
                              Text(
                                'Privacy Policy',
                                style: AppText.body1,
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (!(FirebaseAuth.instance.currentUser?.isAnonymous ?? false)) ...[
                        SizedBox(height: AppSpacing.l),
                        ProfileDivider(),
                        SizedBox(height: AppSpacing.l),
                        SizedBox(
                          height: 24,
                          child: DashTouchable(
                            onTap: () {
                              context.pushNamed('delete-account');
                            },
                            name: AnalyticsEvent.deleteAccount,
                            child: Row(
                              children: [
                                SvgPicture.asset(
                                  'assets/svg/profile/delete_account_icon.svg',
                                ),
                                SizedBox(width: AppSpacing.m),
                                Text(
                                  'Delete Account',
                                  style: AppText.body1,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                      if (settingsState.isLoggedIn) ...[
                        SizedBox(height: AppSpacing.l),
                        ProfileDivider(),
                        SizedBox(height: AppSpacing.l),
                        SizedBox(
                          height: 24,
                          child: DashTouchable(
                            onTap: () {
                              showDashBottomSheet(
                                context: context,
                                backgroundColor: AppColor.black1,
                                child: LogoutPrompt(),
                              );
                            },
                            name: AnalyticsEvent.logOut,
                            child: Row(
                              children: [
                                SvgPicture.asset(
                                  'assets/svg/profile/log_out_icon.svg',
                                ),
                                SizedBox(width: AppSpacing.m),
                                Text(
                                  'Log Out',
                                  style: AppText.body1,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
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
                          if (settingsState.packageInfo != null)
                            Text(
                              'App version v ${settingsState.packageInfo?.version} + ${settingsState.packageInfo?.buildNumber}',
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
                                          'App Feedback - App v${settingsState.packageInfo?.version} + ${settingsState.packageInfo?.buildNumber}',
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
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
