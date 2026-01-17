import 'package:authentication/src/cubit/login_cubit.dart';
import 'package:authentication/src/widgets/generic_login.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

class FacebookLogin extends StatelessWidget {
  const FacebookLogin({
    super.key,
    required this.state,
    required this.isPrimary,
  });

  final LoginState state;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    return GenericLoginWidget(
      widgetKey: 'facebook_login_button',
      onTap: () {
        context.read<LoginCubit>().logInWithFacebook(
              () => Navigator.pop(context),
            );
      },
      state: state,
      icon: SvgPicture.asset(
        'assets/svg/facebook_icon.svg',
        package: 'authentication',
      ),
      data: {
        //  AnalyticsTrackingProperties.type.name: LoginType.gmail.name,
        //  AnalyticsTrackingProperties.position.name:
        //      widget.isBottomSheet ? LoginPosition.bottomSheet.name : LoginPosition.mainScreen.name,
        //  AnalyticsTrackingProperties.source.name: state.loginInitiateSource?.name,
      },
      isPrimary: isPrimary,
      text: 'Login with Facebook',
    );
  }
}
