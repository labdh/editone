import 'package:analytics/analytics.dart';
import 'package:component_library/component_library.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class DashCheckbox extends StatelessWidget {
  final bool isChecked;
  final double radius;
  final Function onTap;
  final Map<String, dynamic>? data;

  const DashCheckbox({
    super.key,
    required this.isChecked,
    required this.onTap,
    this.radius = 12.0,
    this.data,
  });

  @override
  Widget build(BuildContext context) {
    return DashTouchable(
      onTap: () => onTap.call(),
      name: AnalyticsEvent.checkboxToggle,
      data: {'checked': isChecked, ...?data},
      child: isChecked
          ? Container(
              width: 2 * radius,
              height: 2 * radius,
              decoration: BoxDecoration(
                color: AppColor.primary,
                borderRadius: BorderRadius.circular(radius),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xxs),
                child: SvgPicture.asset(
                  'assets/svg/tick.svg',
                  color: AppColor.baseWhite,
                ),
              ),
            )
          : Container(
              width: 2 * radius,
              height: 2 * radius,
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(radius),
                border: Border.all(color: AppColor.baseGray, width: 1),
              ),
            ),
    );
  }
}
