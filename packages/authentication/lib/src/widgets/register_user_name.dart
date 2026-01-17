import 'package:analytics/enums/analytics_enum.dart';
import 'package:authentication/src/cubit/login_cubit.dart';
import 'package:authentication/src/widgets/register_user_dob.dart';
import 'package:component_library/component_library.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

class RegisterUserName extends StatefulWidget {
  RegisterUserName({super.key});

  @override
  State<RegisterUserName> createState() => _RegisterUserNameState();
}

class _RegisterUserNameState extends State<RegisterUserName> {
  String name = '';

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
                        'Almost done',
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
                    'What should we call you?',
                    style: AppText.body1,
                  ),
                  SizedBox(
                    height: AppSpacing.l,
                  ),
                  DashTextField(
                    key: const Key('register_name_text_field'),
                    fillColor: AppColor.black2,
                    enableColor: AppColor.baseGray,
                    focusColor: AppColor.gray1.withValues(alpha: 0.4),
                    textStyle: AppText.body1,
                    hint: 'Enter your name',
                    hintStyle: AppText.body2.copyWith(color: AppColor.gray1, height: 0),
                    keyboardType: TextInputType.name,
                    onTapOutside: (event) {
                      FocusManager.instance.primaryFocus?.unfocus();
                    },
                    onChanged: (value) {
                      name = value;
                    },
                  ),
                  SizedBox(
                    height: AppSpacing.l,
                  ),
                  DashTouchable(
                    onTap: () {
                      context.read<LoginCubit>().updateDisplayName(name, context);
                      Navigator.pop(context);
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        builder: (context) => RegisterUserDob(),
                      );

                      // Navigator.pop(context);
                    },
                    name: AnalyticsEvent.confirmNameChange,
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
