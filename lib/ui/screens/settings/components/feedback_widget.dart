import 'package:component_library/component_library.dart';
import 'package:core/constants/static_links.dart';
import 'package:core/services/shared_preference_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:url_launcher/url_launcher.dart';

import '../state/settings_state.dart';

class FeedbackWidget extends StatelessWidget {
  const FeedbackWidget({super.key});

  Future<void> openUrl(Uri link, BuildContext context) async {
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
  Widget build(BuildContext context) {
    return Center(
      child: DashDialog(
        content: DashDialogContent(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.m),
            child: Column(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    image: DecorationImage(
                      image: AssetImage('assets/icons/icon.png'),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.m),
                Text(
                  "Would you mind giving us your feedback?",
                  style: AppText.heading3,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.m),
                Text(
                  "We'd try our best to improve for you.",
                  style: AppText.body2,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        actions: [
          DashDialogAction(
            primary: false,
            label: 'Okay',
            onPressed: () async {
              Navigator.pop(context);
              openUrl(
                Uri(
                  scheme: 'mailto',
                  path: supportEmail,
                  query: encodeQueryParameters(
                    <String, String>{
                      'subject':
                          'App Feedback: v${SettingsState().packageInfo?.version} - ${GetIt.instance.get<SharedPreferenceService>().getString(SharedPreferenceKey.countryCode)}',
                      'body':
                          'Please share your feedback here.\n\nThank you for using our app\nUser Id: ${FirebaseAuth.instance.currentUser?.uid}',
                    },
                  ),
                ),
                context,
              );
            },
          ),
          DashDialogAction(
            primary: true,
            label: 'No, Thanks',
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}
