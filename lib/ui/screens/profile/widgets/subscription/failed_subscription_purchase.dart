import 'package:component_library/component_library.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_svg/flutter_svg.dart';

class FailedSubscriptionPurchase extends StatelessWidget {
  const FailedSubscriptionPurchase({super.key});

  @override
  Widget build(BuildContext context) {
    return DashDialogContent(
      margins: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m, vertical: 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 44,
              height: 44,
              child: SvgPicture.asset('assets/svg/profile/warning_icon.svg'),
            ),
            SizedBox(
              height: AppSpacing.l,
            ),
            Text(
              'Payment Failed',
              style: AppText.heading2,
            ),
            const SizedBox(height: AppSpacing.xs),
            SizedBox(
              height: 40,
              child: RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    text: 'We couldn\'t process your payment. Please try again.',
                    style: AppText.body2,
                  )),
            ),
          ],
        ),
      ),
    );
  }
}
