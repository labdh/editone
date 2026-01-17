import 'dart:async';

import 'package:analytics/enums/analytics_enum.dart';
import 'package:authentication/authentication.dart';
import 'package:component_library/component_library.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:pinput/pinput.dart';

class PhoneOtp extends StatefulWidget {
  const PhoneOtp({
    super.key,
    this.phoneNumber,
    required this.isBottomSheet,
    this.focusNode,
  });

  final String? phoneNumber;
  final bool isBottomSheet;
  final FocusNode? focusNode;

  @override
  PhoneOtpState createState() => PhoneOtpState();
}

class PhoneOtpState extends State<PhoneOtp> {
  final pinController = TextEditingController();
  bool isTimerRunning = true;
  String errorMessage = '';
  bool hasShownError = true;
  bool clearText = false;

  int _start = 60;
  Timer? _timer;

  @override
  void initState() {
    startTimer();
    super.initState();
  }

  void resetTimer() {
    setState(() {
      isTimerRunning = true;
      _start = 60; // Reset the timer value to 60 seconds
    });
    startTimer(); // Start the timer again
  }

  void startTimer() {
    const oneSec = Duration(seconds: 1);
    _timer = Timer.periodic(
      oneSec,
      (Timer timer) {
        if (_start == 0) {
          setState(() {
            isTimerRunning = false;
            timer.cancel();
          });
        } else {
          setState(() {
            _start--;
          });
        }
      },
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    pinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthLoadedState && !state.user.isAnonymous) {
          Navigator.pop(context);
        }
      },
      child: BlocConsumer<LoginCubit, LoginState>(
        listener: (context, state) {
          if (state.errorMessage?.isNotEmpty ?? false) {
            setState(() {
              hasShownError = true;
              errorMessage = state.errorMessage!;
            });
          }

          if (state.smsCode != null && state.smsCode!.isNotEmpty) {
            pinController.setText(state.smsCode!);
          }
        },
        builder: (context, state) {
          if (TickerMode.of(context) == true && (state.smsVerified ?? false)) {
            Navigator.pop(context);
          }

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
                              'Enter the OTP',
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
                          'We have sent a one time password to',
                          style: AppText.body1,
                        ),
                        Text(
                          '${widget.phoneNumber}',
                          style: AppText.body1,
                        ),
                        const SizedBox(
                          height: AppSpacing.l,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 194,
                              height: 52,
                              decoration: BoxDecoration(
                                  color: AppColor.black2,
                                  border: Border.all(color: AppColor.baseGray),
                                  borderRadius: BorderRadius.circular(AppSpacing.s)),
                              child: Pinput(
                                key: const Key('otp_input_field'),
                                autofocus: true,
                                defaultPinTheme: PinTheme(
                                    height: 41, width: 41, textStyle: AppText.body1, decoration: BoxDecoration()),
                                length: 6,
                                pinputAutovalidateMode: PinputAutovalidateMode.disabled,
                                preFilledWidget: Text(
                                  '•',
                                  style: AppText.body1,
                                ),
                                showCursor: false,
                                controller: pinController,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(
                          height: AppSpacing.l,
                        ),
                        Padding(
                          padding: const EdgeInsets.all(AppSpacing.m),
                          child: DashTouchable(
                            onTap: () {
                              context
                                  .read<LoginCubit>()
                                  .loginWithPhone(
                                    context,
                                    pinController.text,
                                  )
                                  .then((_) {
                                if (context.read<LoginCubit>().state.errorMessage != null) {
                                  showDashSnackBar(
                                      message: 'Provide correct OTP',
                                      context: context,
                                      iconAssetPath: 'assets/svg/profile/warning_icon.svg');
                                } else if (context.read<LoginCubit>().state.newUser ?? false) {
                                  showModalBottomSheet(
                                    context: context,
                                    isScrollControlled: true,
                                    builder: (context) => RegisterUserName(),
                                  );
                                  Navigator.pop(context);
                                  Navigator.pop(context);
                                }
                              });
                            },
                            name: AnalyticsEvent.logInInitiate,
                            data: {
                              AnalyticsTrackingProperties.type.name: LoginType.phone.name,
                            },
                            child: ValueListenableBuilder<TextEditingValue>(
                              valueListenable: pinController,
                              builder: (context, value, child) {
                                bool isOtpValid = value.text.length == 6;

                                return Container(
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: isOtpValid ? AppColor.primary : AppColor.baseGray,
                                    borderRadius: BorderRadius.circular(AppSpacing.s),
                                  ),
                                  child: Center(
                                    child: Text(
                                      'Continue',
                                      style: AppText.heading3.copyWith(
                                        color: isOtpValid ? AppColor.baseWhite : AppColor.gray1,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        isTimerRunning
                            ? Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text(
                                    'Wait for $_start seconds before requesting again',
                                    style: AppText.body2,
                                  ),
                                ],
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text(
                                    'Did not get code?',
                                    style: AppText.body2,
                                  ),
                                  DashTouchable(
                                    name: AnalyticsEvent.share,
                                    onTap: () {
                                      context.read<LoginCubit>().verifyPhoneNumber(
                                        context,
                                        widget.phoneNumber!,
                                        true,
                                        (success) {
                                          if (success) {
                                            pinController.clear();
                                            setState(() {
                                              clearText = true;
                                            });
                                            resetTimer();
                                          }
                                        },
                                      );
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.only(),
                                      child: Text(
                                        ' Send Again',
                                        style: AppText.body2.copyWith(
                                          color: AppColor.primary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                        SizedBox(height: AppSpacing.xxxl * 2),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'By signing up, you agree to our ',
                              style: AppText.label1.copyWith(
                                color: AppColor.gray1,
                              ),
                            ),
                            Text(
                              'Terms of Service',
                              style: AppText.label1.copyWith(
                                decoration: TextDecoration.underline,
                              ),
                            ),
                            Text(
                              ' &',
                              style: AppText.label1.copyWith(
                                color: AppColor.gray1,
                              ),
                            ),
                            Text(
                              ' Privacy Policy',
                              style: AppText.label1.copyWith(
                                decoration: TextDecoration.underline,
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
        },
      ),
    );
  }
}
