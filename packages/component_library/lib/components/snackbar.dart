import 'package:analytics/enums/analytics_enum.dart';
import 'package:component_library/component_library.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';

final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

void showDashSnackBar({
  required String message,
  BuildContext? context,
  String? iconAssetPath = null,
  int durationInMs = 2000,
  Function? onTap,
  double bottomPadding = AppSpacing.xxl,
  Color backgroundColor = AppColor.black2,
  bool showToast = false,
  ToastGravity toastGravity = ToastGravity.BOTTOM,
  Color toastBackgroundColor = AppColor.black2,
}) {
  final currentContext = context ?? scaffoldMessengerKey.currentContext;

  if (currentContext == null || showToast) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_LONG,
      gravity: toastGravity,
      backgroundColor: toastBackgroundColor,
    );
    return;
  }

  ScaffoldMessenger.of(currentContext).showSnackBar(
    SnackBar(
      duration: Duration(milliseconds: durationInMs),
      elevation: 0,
      padding: EdgeInsets.fromLTRB(
        AppSpacing.s,
        AppSpacing.s,
        AppSpacing.s,
        bottomPadding,
      ),
      backgroundColor: Colors.transparent,
      content: SnackBarContent(
        backgroundColor: backgroundColor,
        message: message,
        iconPath: iconAssetPath,
        onTap: onTap,
      ),
    ),
  );
}

class SnackBarContent extends StatelessWidget {
  final Color backgroundColor;
  final String message;
  final String? iconPath;
  final Function? onTap;

  const SnackBarContent({
    super.key,
    required this.backgroundColor,
    required this.message,
    this.iconPath,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return DashTouchable(
      onTap: () => onTap?.call(),
      name: AnalyticsEvent.snackBarClick,
      data: {'message': message},
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppBorder.s),
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.m),
              decoration: BoxDecoration(
                color: backgroundColor,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      if (iconPath != null)
                        Padding(
                          padding: const EdgeInsets.only(
                            right: AppSpacing.s,
                          ),
                          child: SvgPicture.asset(
                            iconPath!,
                            height: 20,
                          ),
                        ),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.7,
                        ),
                        child: Text(
                          message,
                          style: AppText.body2,
                          softWrap: true,
                        ),
                      ),
                    ],
                  ),
                  DashTouchable(
                    name: AnalyticsEvent.snackBarClose,
                    animate: false,
                    onTap: () {
                      ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    },
                    child: Icon(
                      Icons.close,
                      color: AppColor.baseWhite,
                      size: 20,
                    ),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
