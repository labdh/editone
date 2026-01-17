import 'package:analytics/enums/analytics_enum.dart';
import 'package:authentication/authentication.dart';
import 'package:component_library/component_library.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

class UpdateNamePrompt extends StatelessWidget {
  UpdateNamePrompt({super.key});

  String name = FirebaseAuth.instance.currentUser?.displayName ?? '';

  @override
  Widget build(BuildContext context) {
    return CupertinoPopupSurface(
      child: Container(
        color: AppColor.black1,
        height: MediaQuery.sizeOf(context).height * 0.4,
        width: MediaQuery.sizeOf(context).width,
        child: Stack(
          children: [
            Image.asset(
              "assets/png/background.png",
              package: 'authentication',
              width: MediaQuery.sizeOf(context).width,
              fit: BoxFit.fitWidth,
              opacity: const AlwaysStoppedAnimation(0.2),
            ),
            Container(
              width: MediaQuery.sizeOf(context).width,
              padding: EdgeInsets.all(AppSpacing.m),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SvgPicture.asset(
                    'assets/svg/drag_handle.svg',
                    package: 'authentication',
                  ),
                  DashTouchable(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    name: AnalyticsEvent.closeButton,
                    child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                      SvgPicture.asset(
                        'assets/svg/close_button.svg',
                        package: 'authentication',
                      ),
                    ]),
                  ),
                  SizedBox(
                    height: AppSpacing.m,
                  ),
                  Text(
                    'What should we call you?',
                    style: AppText.body1,
                  ),
                  SizedBox(
                    height: AppSpacing.l,
                  ),
                  DashTextField(
                      key: const Key('update_name_text_field'),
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
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9-]')),
                      ],
                      initialValue: FirebaseAuth.instance.currentUser?.displayName,
                      onChanged: (value) {
                        name = value;
                      }),
                  SizedBox(
                    height: AppSpacing.l,
                  ),
                  DashTouchable(
                    onTap: () async {
                      try{
                        showDashSnackBar(message: 'Updating user name...',context: context);
                        await context.read<LoginCubit>().updateDisplayName(name,context);
                        Navigator.pop(context);
                        showDashSnackBar(message: 'User name updated',context: context);
                      }
                      catch(e){
                        showDashSnackBar(message: 'Failed to update user name',context: context);
                      }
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
