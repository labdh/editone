import 'package:component_library/component_library.dart';
import 'package:flutter/cupertino.dart';

class PaymentSuccess extends StatelessWidget {
  final int amount;

  const PaymentSuccess({
    super.key,
    required this.amount,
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
                Image.asset(
                  'assets/images/payment_success.png',
                  width: MediaQuery.sizeOf(context).width / 2,
                ),
                const SizedBox(height: AppSpacing.m),
                Text(
                  "Wallet Recharged",
                  style: AppText.heading3,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  "${amount} coins credited to your account",
                  style: AppText.body2,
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
