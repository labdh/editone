import 'package:analytics/enums/analytics_enum.dart';
import 'package:authentication/authentication.dart';
import 'package:component_library/component_library.dart';
import 'package:core/components/dash_cached_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:reels/ui/screens/profile/state/profile_state.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key});

  Widget anonymousUserView(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            SizedBox(
              width: 64,
              height: 64,
              child: SvgPicture.asset(
                'assets/svg/profile/guest_profile_icon.svg',
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
              child: SizedBox(
                width: MediaQuery.sizeOf(context).width * 0.4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Guest',
                      style: AppText.heading1,
                    ),
                    Flexible(
                      child: Text(
                        'Login to get rewards & save progress',
                        style: AppText.body3,
                        softWrap: true,
                        maxLines: 2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        DashButton(
          label: 'Login',
          onPressed: () {
            showModalBottomSheet<Widget>(
              context: context,
              useRootNavigator: true,
              isDismissible: true,
              isScrollControlled: true,
              builder: (context) => LoginPrompt(),
            );
          },
          name: AnalyticsEvent.logIn,
        ),
      ],
    );
  }

  Widget loggedInView(BuildContext context, User user) {
    final String? userProfilePicture = user.photoURL;
    final String signinId = user.providerData
        .map((provider) => provider.email ?? provider.phoneNumber ?? '')
        .firstWhere((id) => id.isNotEmpty, orElse: () => '');
    final colorList = [
      Color(0xFFF59595),
      Color(0xFFE38CF3),
      Color(0xFF64B5F6),
      Color(0xFF4DB6AC),
      Color(0xFF81C784),
      Color(0xFFFCE58B),
      Color(0xFFFDD196),
      Color(0xFFA1887F),
      Color(0xFF90A4AE),
    ];
    final initial = (user.displayName?.isNotEmpty == true) ? user.displayName![0].toUpperCase() : '';
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            SizedBox(
              width: 64,
              height: 64,
              child: userProfilePicture != null
                  ? Container(
                      decoration: BoxDecoration(
                        border: Border.all(
                          width: 1,
                          color: AppColor.baseGray,
                        ),
                        borderRadius: BorderRadius.circular(64),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(64),
                        child: DashCachedImage(
                          imageUrl: userProfilePicture,
                          fit: BoxFit.contain,
                          width: 64,
                          resizeWidth: 64,
                        ),
                      ),
                    )
                  : CircleAvatar(
                      radius: 32,
                      backgroundColor: colorList[initial.hashCode % colorList.length],
                      child: Text(
                        initial,
                        style: AppText.heading1.copyWith(
                          color: AppColor.baseBlack,
                        ),
                      ),
                    ),
            ),
            SizedBox(
              width: AppSpacing.m,
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.6),
                  child: Text(
                    user.displayName ?? '',
                    style: AppText.heading2,
                    softWrap: true,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  signinId,
                  style: AppText.body3,
                ),
              ],
            ),
          ],
        ),
        DashTouchable(
          onTap: () {
            showModalBottomSheet<Widget>(
              context: context,
              useRootNavigator: true,
              builder: (context) => UpdateNamePrompt(),
            );
          },
          name: AnalyticsEvent.editName,
          child: SizedBox(
            width: 30,
            height: 30,
            child: SvgPicture.asset(
              'assets/svg/profile/edit_name.svg',
            ),
          ),
        )
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final profileState = context.watch<ProfileState>();

    final isAnonymous = profileState.user?.isAnonymous ?? true;

    return SizedBox(
      height: 73,
      child: isAnonymous
          ? anonymousUserView(context)
          : loggedInView(
              context,
              profileState.user!,
            ),
    );
  }
}
