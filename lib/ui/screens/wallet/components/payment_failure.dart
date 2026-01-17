import 'package:component_library/component_library.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_svg/flutter_svg.dart';

class PaymentFailure extends StatelessWidget {
  const PaymentFailure({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: DashDialog(
        content: DashDialogContent(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.m),
            child: Column(
              children: [
                SvgPicture.asset(
                  'assets/svg/wallet/payment_error.svg',
                  width: 60,
                ),
                const SizedBox(height: AppSpacing.m),
                Text(
                  "Payment Failed",
                  style: AppText.heading3,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  "We couldn’t process your payment. Please try again.",
                  style: AppText.body2,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        actions: [
          DashDialogAction(
              primary: true,
              label: 'Okay',
              onPressed: () {
                Navigator.pop(context);
              }),
        ],
      ),
    );
  }
}
