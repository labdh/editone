import 'package:analytics/enums/analytics_enum.dart';
import 'package:authentication/authentication.dart';
import 'package:component_library/component_library.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

class RegisterUserDob extends StatefulWidget {
  RegisterUserDob({super.key});

  @override
  State<RegisterUserDob> createState() => _RegisterUserDobState();
}

class _RegisterUserDobState extends State<RegisterUserDob> {
  DateTime userBirthday = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return CupertinoPopupSurface(
      child: Container(
        color: AppColor.black1,
        height: MediaQuery.sizeOf(context).height * 0.75,
        width: MediaQuery.sizeOf(context).width,
        child: Stack(
          children: [
            Image.asset(
              "assets/png/background.png",
              package: 'authentication',
              width: MediaQuery.sizeOf(context).width,
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.m),
              child: Column(
                children: [
                  SvgPicture.asset(
                    'assets/svg/drag_handle.svg',
                    package: 'authentication',
                  ),
                  SizedBox(
                    height: AppSpacing.xl,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      DashTouchable(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        name: AnalyticsEvent.closeButton,
                        child: SvgPicture.asset(
                          'assets/svg/chevron.svg',
                          package: 'authentication',
                          width: 22,
                          height: 17,
                        ),
                      ),
                      Text(
                        'One more step to go',
                        style: AppText.heading2,
                      ),
                      SizedBox(
                        width: AppSpacing.s,
                      ),
                    ],
                  ),
                  SizedBox(
                    height: AppSpacing.xxxl,
                  ),
                  Text(
                    'When\'s your birthday?',
                    style: AppText.body1,
                  ),
                  SizedBox(
                    height: AppSpacing.l,
                  ),
                  DashTouchable(
                    name: AnalyticsEvent.selectDOB,
                    onTap: () {
                      showCupertinoModalPopup<void>(
                        context: context,
                        builder: (BuildContext context) => Container(
                          height: 216,
                          padding: const EdgeInsets.only(top: 6.0),
                          // The Bottom margin is provided to align the popup above the system
                          // navigation bar.
                          margin: EdgeInsets.only(
                            bottom: MediaQuery.of(context).viewInsets.bottom,
                          ),
                          // Provide a background color for the popup.
                          color: CupertinoColors.systemBackground.resolveFrom(context),
                          // Use a SafeArea widget to avoid system overlaps.
                          child: SafeArea(
                            top: false,
                            child: CupertinoDatePicker(
                              initialDateTime: userBirthday,
                              mode: CupertinoDatePickerMode.date,
                              use24hFormat: true,
                              // This shows day of week alongside day of month
                              showDayOfWeek: false,
                              // This is called when the user changes the date.
                              onDateTimeChanged: (DateTime newDate) {
                                setState(() => userBirthday = newDate);
                              },
                              maximumDate: DateTime.now(),
                            ),
                          ),
                        ),
                      );
                    },
                    child: Container(
                      width: MediaQuery.sizeOf(context).width,
                      height: 52,
                      decoration: BoxDecoration(
                        color: AppColor.black2,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.s,
                        ),
                        border: Border.all(
                          color: AppColor.baseGray,
                        ),
                      ),
                      padding: EdgeInsets.only(
                        left: AppSpacing.m,
                        top: AppSpacing.m,
                      ),
                      child: Text(
                        '${userBirthday.day} ${DateFormat.MMMM().format(userBirthday)} ${userBirthday.year}',
                        style: AppText.body1,
                      ),
                    ),
                  ),
                  SizedBox(
                    height: AppSpacing.l,
                  ),
                  DashTouchable(
                    onTap: () {
                      context.read<LoginCubit>().updateUserDOB(userBirthday);
                      Navigator.pop(context);
                    },
                    name: AnalyticsEvent.confirmDOB,
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColor.primary,
                        borderRadius: BorderRadius.circular(AppSpacing.s),
                      ),
                      child: Center(
                        child: Text(
                          'Done',
                          style: AppText.heading3.copyWith(color: AppColor.baseWhite),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: AppSpacing.xxxl * 2),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'By signing up, you agree to our Terms of Service & Privacy Policy',
                        style: AppText.label1.copyWith(
                          color: AppColor.gray1,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
