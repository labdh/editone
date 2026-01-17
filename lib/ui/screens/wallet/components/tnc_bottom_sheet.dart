import 'package:component_library/component_library.dart';
import 'package:core/constants/static_links.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class TnCBottomSheet extends StatelessWidget {
  const TnCBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(
        AppSpacing.m,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Please read before purchasing',
            style: AppText.heading3,
          ),
          SizedBox(
            height: AppSpacing.s,
          ),
          Text(
            '\u2022  Dashcash is used to unlock episodes or support creators.'
            '\n\u2022  Join Dashtoon to have Dashcash and unlocked episodes linked to your Dashtoon account and access on any iOS platform.'
            '\n\u2022  Purchased Dashcash is stored safely in your Dashtoon account if you reinstall the app or log in on a new device.'
            '\n\u2022  Purchased Dashcash and unlocked episodes are not refundable.',
            style: AppText.body2.copyWith(color: Colors.white.withOpacity(0.75), height: 1.5),
          ),
          RichText(
            text: TextSpan(children: [
              TextSpan(
                  text: '\u2022  By purchasing Dashcash, you agree to our ',
                  style: AppText.body2.copyWith(color: Colors.white.withOpacity(0.75), height: 1.5)),
              TextSpan(
                  text: 'Terms of Use',
                  style: AppText.body2.copyWith(color: Colors.blue, height: 1.5),
                  recognizer: TapGestureRecognizer()
                    ..onTap = () {
                      launchUrl(Uri.parse(termsAndConditionLink), mode: LaunchMode.externalApplication);
                    }),
            ]),
          )
        ],
      ),
    );
  }
}
