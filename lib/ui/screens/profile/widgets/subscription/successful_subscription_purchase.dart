import 'package:component_library/component_library.dart';
import 'package:flutter/cupertino.dart';

class SuccessfulSubscriptionPurchase extends StatelessWidget {
  const SuccessfulSubscriptionPurchase({super.key});

  @override
  Widget build(BuildContext context) {
    return DashDialogContent(
      margins: EdgeInsets.symmetric(horizontal: AppSpacing.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset(
            'assets/images/vip_membership_diamond.png',
            width: 84,
            height: 84,
          ),
          SizedBox(
            height: AppSpacing.l,
          ),
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(children: [
              TextSpan(
                text: 'Congratulations\n',
                style: AppText.heading3,
              ),
              TextSpan(
                text: 'You are a VIP Member now!\n',
                style: AppText.heading3,
              ),
            ]),
          ),
          SizedBox(
            height: AppSpacing.xxs,
          ),
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              text: 'Enjoy unlimited shows ad-free',
              style: AppText.body2.copyWith(height: 1),
            ),
          )
        ],
      ),
    );
  }
}
