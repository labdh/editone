import 'package:analytics/analytics.dart';
import 'package:component_library/component_library.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class DashDialog extends StatelessWidget {
  final List<DashDialogAction> actions;
  final DashDialogContent content;
  final Color? backgroundColor;
  final double? width;
  final double? height;

  const DashDialog({
    super.key,
    required this.content,
    this.actions = const [],
    this.backgroundColor,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.all(
          Radius.elliptical(2 * AppBorder.s, 2 * AppBorder.s),
        ),
      ),
      child: SizedBox(
        width: width ?? MediaQuery.sizeOf(context).width * 0.8,
        height: height,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.only(
              topLeft: Radius.elliptical(2 * AppBorder.s, AppBorder.s),
              topRight: Radius.elliptical(2 * AppBorder.s, AppBorder.s),
            ),
          ),
          child: BlurContainer(
            blurSigma: 15,
            padding: EdgeInsets.zero,
            backgroundColor: backgroundColor ?? AppColor.black2.withValues(alpha: 0.75),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                content,
                ...actions,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DashDialogContent extends StatelessWidget {
  final Widget child;
  final EdgeInsets? margins;

  const DashDialogContent({
    super.key,
    required this.child,
    this.margins,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margins ?? EdgeInsets.symmetric(
        vertical: AppSpacing.m,
          ),
      child: child,
    );
  }
}

class DashDialogAction extends StatelessWidget {
  final String label;
  final bool primary;
  final VoidCallback onPressed;

  const DashDialogAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.primary = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Divider(
          height: 2,
          color: Color(0x99464E6D),
          thickness: 0.33,
        ),
        SizedBox(
          height: 48,
          width: double.infinity,
          child: DashButton(
            label: label,
            onPressed: () {
              HapticFeedback.mediumImpact();
              onPressed();
            },
            textStyle: AppText.heading3.copyWith(
              color: primary ? AppColor.primary : AppColor.baseWhite,
            ),
            color: Colors.transparent,
            name: AnalyticsEvent.dashDialogAction,
          ),
        ),
      ],
    );
  }
}
