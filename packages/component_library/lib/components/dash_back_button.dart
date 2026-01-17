import 'package:analytics/analytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import '../constants/constants.dart';
import '../constants/spacing_style.dart';
import 'dash_touchable.dart';

class DashBackButton extends StatelessWidget {
  final Function onTap;
  final Color? backgroundColor;
  final EdgeInsetsGeometry padding;

  const DashBackButton(
      {super.key,
      required this.onTap,
      this.backgroundColor = Colors.transparent,
      this.padding = const EdgeInsets.all(AppSpacing.m)});

  @override
  Widget build(BuildContext context) {
    return DashTouchable(
      onTap: () => onTap.call(),
      name: AnalyticsEvent.back,
      child: Container(
        color: backgroundColor,
        padding: padding,
        child: SizedBox(
          width: kMinTouchableSize,
          height: kMinTouchableSize,
          child: SvgPicture.asset(
            height: 20,
            width: 20,
            'assets/svg/back_angle.svg',
            semanticsLabel: 'Go Back',
          ),
        ),
      ),
    );
  }
}
