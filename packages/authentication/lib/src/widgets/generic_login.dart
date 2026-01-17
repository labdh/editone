import 'package:analytics/enums/analytics_enum.dart';
import 'package:authentication/src/cubit/login_cubit.dart';
import 'package:component_library/component_library.dart';
import 'package:flutter/material.dart';

class GenericLoginWidget extends StatelessWidget {
  const GenericLoginWidget({
    super.key,
    required this.isPrimary,
    required this.state,
    required this.onTap,
    required this.icon,
    required this.text,
    required this.widgetKey,
    this.data,
  });

  final bool isPrimary;
  final LoginState state;
  final VoidCallback onTap;
  final Widget icon;
  final Map<String, dynamic>? data;
  final String text;
  final String widgetKey;

  @override
  Widget build(BuildContext context) {
    return DashTouchable(
      name: AnalyticsEvent.logInInitiate,
      data: data,
      key: Key(widgetKey),
      // name: AnalyticsEvents.logInInitiate,
      // eventData: eventData,
      // margin: const EdgeInsets.only(left: Paddings.medium, right: Paddings.medium),
      onTap: onTap,
      child: Container(
        width: 54,
        height: 54,
        padding: EdgeInsets.symmetric(vertical: AppSpacing.s),
        decoration: BoxDecoration(
          color: AppColor.primary.withOpacity(0.12),
          borderRadius: BorderRadius.circular(AppSpacing.s),
          border: Border.all(color: AppColor.primary.withOpacity(0.66), width: 1),
        ),
        child: SizedBox(
          width: 24,
          height: 24,
          child: icon,
        ),
      ),
    );
  }
}
