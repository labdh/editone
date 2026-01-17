import 'package:analytics/enums/analytics_enum.dart';
import 'package:authentication/src/widgets/generic_login.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../authentication.dart';

class AppleLogin extends StatelessWidget {
  const AppleLogin({
    super.key,
    required this.state,
    required this.isPrimary,
  });

  final LoginState state;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    return GenericLoginWidget(
      widgetKey: 'apple_login_button',
      onTap: () {
        context.read<LoginCubit>().logInWithApple(() {});
      },
      state: state,
      icon: SvgPicture.asset(
        'assets/svg/apple_icon.svg',
        package: 'authentication',
      ),
      data: {
        AnalyticsTrackingProperties.type.name: LoginType.gmail.name,
      },
      isPrimary: isPrimary,
      text: 'Login with Apple',
    );
  }
}
