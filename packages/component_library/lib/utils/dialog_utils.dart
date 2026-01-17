import 'package:component_library/components/dash_dialog.dart';
import 'package:flutter/cupertino.dart';

void showDashDialog({
  required BuildContext context,
  Alignment alignment = Alignment.center,
  required DashDialogContent content,
  Color? backgroundColor,
  List<DashDialogAction> actions = const [],
  bool useRootNavigator = true,
  bool barrierDismissible = true,
  double? width,
  double? height,
}) {
  showCupertinoModalPopup<Widget>(
    context: context,
    useRootNavigator: useRootNavigator,
    barrierDismissible: barrierDismissible,
    builder: (context) => Container(
      alignment: alignment,
      child: DashDialog(
        content: content,
        actions: actions,
        backgroundColor: backgroundColor,
        width: width,
        height: height,
      ),
    ),
  );
}
