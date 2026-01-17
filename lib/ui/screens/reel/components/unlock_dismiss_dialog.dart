import 'package:component_library/component_library.dart';
import 'package:component_library/utils/dialog_utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';

class UnlockDismissDialog extends StatelessWidget {
  const UnlockDismissDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset(
            'assets/images/money_jar.png',
            width: MediaQuery.sizeOf(context).width / 2,
          ),
          const SizedBox(height: AppSpacing.m),
          Text(
            "Don’t go just yet!",
            style: AppText.heading3,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            "Earn rewards upto 100 coins and enjoy watching the shows",
            style: AppText.body2,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

void showUnlockDismissDialog(BuildContext context) {
  showDashDialog(
    context: context,
    content: DashDialogContent(
      child: UnlockDismissDialog(),
    ),
    actions: [
      DashDialogAction(
        primary: true,
        label: 'Go To Rewards',
        onPressed: () {
          context.pushNamed("wallet");
        },
      ),
      DashDialogAction(
        primary: true,
        label: 'Buy Dashcash',
        onPressed: () {
          context.pushNamed("wallet");
        },
      ),
      DashDialogAction(
        primary: false,
        label: 'Cancel',
        onPressed: () {
          Navigator.pop(context);
        },
      ),
    ],
  );
}
