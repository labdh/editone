import 'package:analytics/analytics.dart';
import 'package:analytics/services/analytics_service.dart';
import 'package:authentication/authentication.dart';
import 'package:component_library/component_library.dart';
import 'package:core/models/base_enum.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../models/enums/positions.dart';
import '../../base/base_page.dart';

class DeleteAccountScreen extends BasePage {
  const DeleteAccountScreen({super.key});

  @override
  DeleteAccountPageState createState() => DeleteAccountPageState();
}

class DeleteAccountPageState extends BaseState<DeleteAccountScreen> with BasicPage {
  bool _isAgreed = false;

  @override
  Widget pageBody() {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthLoadedState && (FirebaseAuth.instance.currentUser?.isAnonymous ?? false)) {
          context.go("");
        }
      },
      child: BlocBuilder<LoginCubit, LoginState>(builder: (loginContext, loginState) {
        return Scaffold(
          backgroundColor: AppColor.black1,
          appBar: AppBar(
            shadowColor: AppColor.black1,
            backgroundColor: AppColor.black1,
            leading: DashBackButton(
              onTap: () {
                context.pop();
              },
            ),
          ),
          body: Container(
            padding: const EdgeInsets.all(AppSpacing.m),
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Delete Account',
                        style: AppText.display,
                      ),
                      const SizedBox(height: AppSpacing.m),
                      Text(
                        'Whoa there, Are you sure you want to hit that delete button?',
                        style: AppText.heading3,
                      ),
                      const SizedBox(height: AppSpacing.l),
                      Text(
                        "Deleting your account is permanent and you will end up losing out on those unlocked episodes and your hard-earned coins. There's no magic spell to bring that back once it's gone.",
                        style: AppText.body1.copyWith(
                          color: AppColor.gray1,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.l),
                      Text(
                        'However...',
                        style: AppText.body1.copyWith(color: AppColor.gray1),
                      ),
                      const SizedBox(height: AppSpacing.l),
                      Text(
                        "We'll hold your account for 30 days when you press delete. If you have a change of heart, we'll be as happy as a lark to let you back in. Just log back into your account and voila, it's like you never left! But once those 30 days ride into the sunset, hold onto your hats, folks - that account is heading to the last roundup. That means, 30 days after you hit delete, your account is gone forever.",
                        style: AppText.body1.copyWith(
                          color: AppColor.gray1,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                    ],
                  ),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppBorder.m),
                      border: Border.all(
                        color: AppColor.baseGray,
                      ),
                    ),
                    padding: const EdgeInsets.all(AppSpacing.m),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'So, are you positively definite you want to leave?',
                          style: AppText.heading3,
                        ),
                        const SizedBox(
                          height: AppSpacing.m,
                        ),
                        Row(
                          children: [
                            DashCheckbox(
                              isChecked: _isAgreed,
                              onTap: () {
                                setState(() {
                                  _isAgreed = !_isAgreed;
                                });
                              },
                            ),
                            const SizedBox(
                              width: AppSpacing.xs,
                            ),
                            Text(
                              'I understand and want to delete my account',
                              style: AppText.body3,
                            ),
                          ],
                        ),
                        const SizedBox(
                          height: AppSpacing.l,
                        ),
                        SizedBox(
                          width: double.infinity,
                          child: DashButton(
                            disabled: !_isAgreed || loginState.isLoading,
                            suffix: loginState.isLoading
                                ? const SizedBox(
                                    height: 24,
                                    width: 24,
                                    child: CircularProgressIndicator(),
                                  )
                                : null,
                            onPressed: () {
                              if (_isAgreed) {
                                // Put your delete account logic here
                                AnalyticsService.instance?.sendEvent(AnalyticsEvent.deleteAccount, {});
                                context.read<LoginCubit>().disableUser().whenComplete(() {
                                  showDashSnackBar(
                                    context: context,
                                    message: 'Account is scheduled to delete after 30 days.',
                                  );
                                  context.pop();
                                  context.pop();
                                });
                              } else {
                                showDashSnackBar(
                                  context: context,
                                  message: 'Please confirm before deleting your account.',
                                );
                              }
                            },
                            name: AnalyticsEvent.deleteAccount,
                            label: loginState.isLoading ? '' : 'Delete My Account',
                          ),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  @override
  BaseEnum screenName() => Position.deleteProfileScreen;
}
