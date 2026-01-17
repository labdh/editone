import 'dart:io';

import 'package:analytics/enums/analytics_enum.dart';
import 'package:authentication/authentication.dart';
import 'package:component_library/component_library.dart';
import 'package:core/constants/static_links.dart';
import 'package:country_calling_code_picker/country.dart';
import 'package:country_calling_code_picker/functions.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class LoginPrompt extends StatefulWidget {
  const LoginPrompt({super.key});

  @override
  State<LoginPrompt> createState() => _LoginPromptState();
}

class _LoginPromptState extends State<LoginPrompt> {
  List<Country> countries = [];
  String countryCode = 'US';

  @override
  void initState() {
    super.initState();

    _fetchCountries(context);
    setCountryCode();
  }

  Future<void> openUrl(Uri link) async {
    if (await canLaunchUrl(link)) {
      await launchUrl(link, mode: LaunchMode.externalApplication);
    } else {
      showDashSnackBar(
        context: context,
        message: 'Could not complete the action. Please try again',
      );
    }
  }

  Future<void> setCountryCode() async {
    final sp = await SharedPreferences.getInstance();
    setState(() {
      countryCode = sp.getString('countryCode') ?? 'US';
    });
  }

  Future<void> _fetchCountries(BuildContext context) async {
    List<Country> fetchedCountries = await getCountries(context);
    fetchedCountries.sort((a, b) => a.name.compareTo(b.name));

    if (!mounted) return;
    setState(() {
      countries = fetchedCountries;
    });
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
        listener: (blocContext, state) {
          if (state.errorMessage?.isNotEmpty ?? false) {
            setState(() {});
          }
        },
        builder: (context, state) {
          return CupertinoPopupSurface(
            child: Container(
              color: AppColor.black1,
              height: MediaQuery.sizeOf(context).height * 0.75,
              width: MediaQuery.sizeOf(context).width,
              child: Stack(
                children: [
                  Positioned(
                    child: Image.asset(
                      "assets/png/background.png",
                      package: 'authentication',
                    ),
                  ),
                  Container(
                    width: MediaQuery.sizeOf(context).width,
                    padding: EdgeInsets.all(AppSpacing.s),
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
                        SvgPicture.asset(
                          'assets/svg/login-logo.svg',
                          width: MediaQuery.sizeOf(context).width / 3,
                        ),
                        SizedBox(
                          height: AppSpacing.m,
                        ),
                        Text('Login or Sign Up to continue', style: AppText.heading2),
                        SizedBox(height: AppSpacing.xxxl),
                        PhoneLogin(
                          state: state,
                          isPrimary: true,
                          countries: countries,
                          countryCode: countryCode,
                        ),
                        SizedBox(height: AppSpacing.xl),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              flex: 1,
                              child: Container(
                                height: 1,
                                color: AppColor.baseGray,
                              ),
                            ),
                            SizedBox(width: AppSpacing.xs),
                            Text(
                              "OR",
                              style: AppText.body3.copyWith(color: AppColor.baseGray),
                            ),
                            SizedBox(width: AppSpacing.xs),
                            Flexible(
                              flex: 1,
                              child: Container(
                                height: 1,
                                color: AppColor.baseGray,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: AppSpacing.xl),
                        Text(
                          'One-click login using',
                          style: AppText.body3.copyWith(color: AppColor.baseGray),
                        ),
                        SizedBox(height: AppSpacing.m),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl * 2),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              GoogleLogin(state: state, isPrimary: false),
                              SizedBox(width: AppSpacing.m),
                              if (Platform.isIOS) ...[
                                AppleLogin(state: state, isPrimary: false),
                                SizedBox(width: AppSpacing.m),
                              ],
                              // FacebookLogin(state: state, isPrimary: false)
                            ],
                          ),
                        ),
                        SizedBox(height: AppSpacing.l),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            RichText(
                              textAlign: TextAlign.center,
                              text: TextSpan(
                                style: AppText.label1.copyWith(
                                  color: AppColor.gray1,
                                ),
                                children: [
                                  const TextSpan(text: 'By signing up, you agree to our '),
                                  TextSpan(
                                    text: 'Terms of Service',
                                    style: AppText.label1.copyWith(
                                      color: Colors.blue,
                                      decoration: TextDecoration.underline,
                                    ),
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = () {
                                        openUrl(Uri.parse(termsAndConditionLink));
                                      },
                                  ),
                                  const TextSpan(text: ' & '),
                                  TextSpan(
                                    text: 'Privacy Policy',
                                    style: AppText.label1.copyWith(
                                      color: Colors.blue,
                                      decoration: TextDecoration.underline,
                                    ),
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = () {
                                        openUrl(Uri.parse(privacyPolicyLink));
                                      },
                                  ),
                                ],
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
