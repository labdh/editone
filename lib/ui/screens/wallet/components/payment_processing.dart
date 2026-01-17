import 'package:component_library/component_library.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_svg/svg.dart';

class PaymentProcessing extends StatelessWidget {
  const PaymentProcessing({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: DashDialog(
        content: DashDialogContent(
          child: Column(
            children: [
              SvgPicture.asset(
                'assets/svg/wallet/payment_processing.svg',
                width: 60,
              ),
              const SizedBox(height: AppSpacing.m),
              Text(
                "Payment Processing",
                style: AppText.heading3,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                "The payment is still being processed. Please wait for confirmation, or check back later.",
                style: AppText.body2,
                textAlign: TextAlign.center,
              ),
            ],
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
