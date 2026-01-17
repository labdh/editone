import 'package:analytics/enums/analytics_enum.dart';
import 'package:authentication/authentication.dart';
import 'package:component_library/component_library.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

class LogoutPrompt extends StatelessWidget {
  const LogoutPrompt({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.m),
      child: Column(
        children: [
          DashTouchable(
            onTap: () {
              Navigator.pop(context);
            },
            name: AnalyticsEvent.closeButton,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                SvgPicture.asset(
                  'assets/svg/close_button.svg',
                  package: 'authentication',
                ),
              ],
            ),
          ),
          SizedBox(
            height: AppSpacing.l,
          ),
          Text('Are you sure, you want to logout?', style: AppText.body1),
          SizedBox(
            height: AppSpacing.l,
          ),
          DashTouchable(
            onTap: () {
              context.read<LoginCubit>().logOut();
              Navigator.pop(context);
              Navigator.pop(context);
            },
            name: AnalyticsEvent.logInInitiate,
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: AppColor.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppSpacing.s),
              ),
              child: Center(
                child: Text(
                  'Yes, Log out',
                  style: AppText.heading3.copyWith(
                    color: AppColor.primary,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            height: AppSpacing.s,
          ),
          DashTouchable(
            onTap: () {
              Navigator.pop(context);
            },
            name: AnalyticsEvent.logOutCancel,
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppSpacing.s),
              ),
              child: Center(
                child: Text(
                  'No, Go back',
                  style: AppText.heading3.copyWith(color: AppColor.gray1),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
