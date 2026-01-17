import 'package:component_library/component_library.dart';
import 'package:core/constants/static_links.dart';
import 'package:flutter/material.dart';
import 'package:in_app_review/in_app_review.dart';


class RateUsConfirmWidget extends StatelessWidget {
  const RateUsConfirmWidget({super.key});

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
                  "Would you mind giving us a good rating?",
                  style: AppText.heading3,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.m),
                Text(
                  "We’d really appreciate it.",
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
            label: 'Sure',
            onPressed: () async {
              Navigator.pop(context);
              final InAppReview inAppReview = InAppReview.instance;
              await inAppReview.openStoreListing(appStoreId: appleAppId);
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
