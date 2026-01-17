import 'package:component_library/component_library.dart';
import 'package:flutter/material.dart';

void showDashBottomSheet(
    {required BuildContext context,
    required Widget child,
    bool isDismissible = true,
    Color backgroundColor = AppColor.baseBlack,
    String? title,
    bool showCloseButton = false,
    bool useRootNavigator = true}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useRootNavigator: useRootNavigator,
    isDismissible: isDismissible,
    backgroundColor: backgroundColor,
    clipBehavior: Clip.hardEdge,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.only(
        topLeft: Radius.elliptical(2 * AppBorder.s, AppBorder.s),
        topRight: Radius.elliptical(2 * AppBorder.s, AppBorder.s),
      ),
    ),
    builder: (context) => DashBottomSheet(
      showCloseButton: showCloseButton,
      title: title,
      child: child,
    ),
  );
}
