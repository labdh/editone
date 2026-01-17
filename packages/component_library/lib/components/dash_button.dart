import 'package:analytics/analytics.dart';
import 'package:component_library/component_library.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

//TODO: Fix buttons
class DashButton extends StatelessWidget {
  final String label;
  final EdgeInsetsGeometry? padding;
  final Color color;
  final Color disabledColor;
  final VoidCallback onPressed;
  final TextStyle? textStyle;
  final Widget? prefix;
  final Widget? suffix;
  final double borderRadius;
  final bool disabled;
  final bool smallButton;
  final bool useTinted;
  final bool enableHaptics;
  final AnalyticsEvent name;
  final Map<String, dynamic>? data;

  const DashButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.padding,
    this.color = AppColor.primary,
    this.textStyle,
    this.prefix,
    this.suffix,
    this.useTinted = false,
    this.smallButton = false,
    this.disabled = false,
    this.disabledColor = CupertinoColors.systemGrey,
    this.borderRadius = AppBorder.m,
    this.enableHaptics = true,
    this.data,
    required this.name,
  });

  @override
  Widget build(BuildContext context) {
    final rowChildren = <Widget>[];
    bool hasPrefix = prefix != null;
    bool hasSuffix = suffix != null;
    if(hasSuffix && !hasPrefix) {
      rowChildren.add(SizedBox(width: AppSpacing.xxs));
    }
    if (prefix != null) {
      rowChildren.add(prefix!);
      rowChildren.add(SizedBox(width: AppSpacing.xxs));
    }
    rowChildren.add(Text(label, style: textStyle ?? AppText.body1.copyWith(height: 1)));
    if (suffix != null) {
      rowChildren.add(SizedBox(width: AppSpacing.xxs));
      rowChildren.add(suffix!);
    }
    if(hasPrefix && !hasSuffix) {
      rowChildren.add(SizedBox(width: AppSpacing.xxs));
    }
    final updatedPadding = padding;

    return DashTouchable(
      animate: true,
      child: useTinted
          ? _getTintedButton(rowChildren, padding: updatedPadding)
          : _getPlainButton(rowChildren, padding: updatedPadding),
      onTap: () {
        if (enableHaptics) HapticFeedback.mediumImpact();
        onPressed();
      },
      name: name,
      data: data,
    );
  }

  Widget _getTintedButton(
    List<Widget> rowChildren, {
    EdgeInsetsGeometry? padding,
  }) {
    return CupertinoButton.tinted(
      padding: padding,
      sizeStyle: smallButton ? CupertinoButtonSize.small : CupertinoButtonSize.medium,
      color: color,
      disabledColor: disabledColor,
      borderRadius: BorderRadius.circular(borderRadius),
      onPressed: !disabled ? onPressed : null,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: rowChildren,
      ),
    );
  }

  Widget _getPlainButton(
    List<Widget> rowChildren, {
    EdgeInsetsGeometry? padding,
  }) {
    return CupertinoButton(
      padding: padding,
      color: color,
      disabledColor: disabledColor,
      borderRadius: BorderRadius.circular(borderRadius),
      onPressed: !disabled ? onPressed : null,
      sizeStyle: smallButton ? CupertinoButtonSize.small : CupertinoButtonSize.medium,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: rowChildren,
      ),
    );
  }
}
