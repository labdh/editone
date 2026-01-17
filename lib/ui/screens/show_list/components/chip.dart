import 'package:analytics/analytics.dart';
import 'package:component_library/component_library.dart';
import 'package:flutter/material.dart';

class GenericChip extends StatelessWidget {
  final String name;
  final bool isSelected;
  final void Function(String)? onClick;

  const GenericChip({
    super.key,
    required this.name,
    required this.isSelected,
    this.onClick,
  });

  @override
  Widget build(BuildContext context) {
    return DashTouchable(
      name: AnalyticsEvent.genreFilter,
      onTap: onClick != null ? () => onClick!(name) : null,
      data: {'chipName': name},
      child: Container(
        constraints: BoxConstraints(
          minWidth: 0,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppBorder.s),
          color: AppColor.black2,
          border: Border.all(
            color: isSelected ? AppColor.baseWhite : AppColor.baseGray,
            width: 1,
          ),
        ),
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.m,
          vertical: AppSpacing.xs,
        ),
        child: Text(
          name,
          style: AppText.body2.copyWith(height: 1),
        ),
      ),
    );
  }
}
