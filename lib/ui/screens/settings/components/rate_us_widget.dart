import 'package:component_library/component_library.dart';
import 'package:flutter/material.dart';
import 'package:reels/ui/screens/settings/components/rate_us_confirm_widget.dart';

import 'feedback_widget.dart';

class RateUsWidget extends StatelessWidget {
  const RateUsWidget({super.key});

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
                  "Enjoying Dashreels?",
                  style: AppText.heading3,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        actions: [
          DashDialogAction(
            primary: false,
            label: 'Yes, I am',
            onPressed: () {
              Navigator.pop(context);
              showDialog(
                context: context,
                builder: (context) => const RateUsConfirmWidget(),
              );
            },
          ),
          DashDialogAction(
            primary: true,
            label: 'Not Really',
            onPressed: () {
              Navigator.pop(context);
              showDialog(
                context: context,
                builder: (context) => const FeedbackWidget(),
              );
            },
          ),
        ],
      ),
    );
  }
}
