import 'package:analytics/enums/analytics_enum.dart';
import 'package:analytics/services/analytics_service.dart';
import 'package:analytics/utils/att_utils.dart';
import 'package:authentication/authentication.dart';
import 'package:component_library/component_library.dart';
import 'package:component_library/utils/dialog_utils.dart';
import 'package:core/logger.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:reels/bloc/ads_cubit/ads_cubit.dart';
import 'package:reels/bloc/iap_bloc/iap_bloc.dart';
import 'package:reels/bloc/subscription_bloc/subscription_cubit.dart';
import 'package:reels/bloc/user_bloc/user_bloc.dart';
import 'package:reels/bloc/wallet_bloc/wallet_bloc.dart';
import 'package:reels/routing/router.dart';
import 'package:reels/ui/screens/profile/widgets/subscription/failed_subscription_purchase.dart';
import 'package:reels/ui/screens/profile/widgets/subscription/successful_subscription_purchase.dart';
import 'package:reels/ui/screens/wallet/components/subscription_processing_overlay.dart';
import 'package:reels/ui/screens/wallet/processing_overlay.dart';
import 'package:reels/utils/admob_util.dart';

class GlobalListeners extends StatefulWidget {
  final Widget child;

  const GlobalListeners({
    super.key,
    required this.child,
  });

  @override
  State<GlobalListeners> createState() => _GlobalListenersState();
}

class _GlobalListenersState extends State<GlobalListeners> {
  @override
  void initState() {
    context.read<AdsCubit>().loadAds();
    context.read<WalletBloc>().add(WalletLoadEvent());
    context.read<UserBloc>().add(UserLoadEvent());
    handleTracking();
    super.initState();
  }

  Future<void> handleTracking() async {
    if (await shouldAskForATT(context)) {
      await askAtt();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<LoginCubit, LoginState>(
          listenWhen: (previous, current) {
            return (previous.errorMessage?.isEmpty ?? true) && (current.errorMessage?.isNotEmpty ?? false);
          },
          listener: (context, state) {
            if (state.phone == null || state.phone == '') {
              showDashSnackBar(message: state.errorMessage ?? 'Unable to log in', context: context);
            }
          },
        ),
        BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthLoadedState) {
              if (state.userChanged) {
                context.read<SubscriptionCubit>().logOut();
                context.read<SubscriptionCubit>().init();
              }
            }
          },
        ),
        BlocListener<IAPBloc, IAPState>(
          listener: (context, state) {
            if (state is IAPAvailableState) {
              if (state.currentPurchaseState == IAPPurchaseState.cancelled) {
                // showDashSnackBar(
                //   context: context,
                //   durationInMs: 1000000,
                //   message: 'Purchase cancelled',
                // );
              }
              if (state.currentPurchaseState == IAPPurchaseState.initiated) {
                final navContext = rootNavigatorKey.currentContext ?? context;
                showProcessingOverlay(navContext);
              }
              if (state.currentPurchaseState == IAPPurchaseState.completed) {
                context.read<WalletBloc>().add(WalletLoadEvent());
              }
            }
          },
        ),
        BlocListener<AdsCubit, AdsState>(
          listener: (context, state) async {
            if (state.state == AdState.displayRequested && state.currentAd != null) {
              try {
                await showDashAds(
                  context: context,
                  ad: state.currentAd!,
                );
              } catch (e) {
                logger.e('Error showing ad: $e');
                AnalyticsService.instance?.sendEvent(AnalyticsEvent.adShowError, {
                  AnalyticsTrackingProperties.error.name: e.toString(),
                });

                showDashSnackBar(
                  message: 'Failed to display an Ad. Please try again later',
                  context: context,
                );

                BlocProvider.of<AdsCubit>(context).loadAds(forceReload: true);
              }
            }
          },
        ),
        BlocListener<SubscriptionCubit, SubscriptionState>(
          listener: (context, state) async {
            final currentContext = rootNavigatorKey.currentState?.context ?? context;

            if (state.subscriptionPurchaseState == null) {
              context.read<AdsCubit>().updateAdIntervals();
            }

            if (state.subscriptionPurchaseState != null) {
              switch (state.subscriptionPurchaseState!) {
                case SubscriptionPurchaseState.initiated:
                  {
                    showSubscriptionProcessingOverlay(currentContext);
                  }
                case SubscriptionPurchaseState.purchased:
                  {
                    context.read<AdsCubit>().updateAdIntervals();

                    showDashDialog(
                      context: currentContext,
                      barrierDismissible: false,
                      content: DashDialogContent(
                        child: SuccessfulSubscriptionPurchase(),
                      ),
                      actions: [
                        DashDialogAction(
                          primary: true,
                          label: 'Okay',
                          onPressed: () {
                            Navigator.pop(currentContext);
                            Navigator.pop(currentContext);
                          },
                        ),
                      ],
                    );
                  }
                case SubscriptionPurchaseState.cancelled:
                  showDashDialog(
                    context: currentContext,
                    barrierDismissible: false,
                    content: DashDialogContent(
                      child: FailedSubscriptionPurchase(),
                    ),
                    actions: [
                      DashDialogAction(
                        primary: true,
                        label: 'Okay',
                        onPressed: () {
                          Navigator.pop(currentContext);
                          Navigator.pop(currentContext);
                        },
                      ),
                    ],
                  );
                case SubscriptionPurchaseState.failed:
                  showDashDialog(
                    context: currentContext,
                    barrierDismissible: false,
                    content: DashDialogContent(
                      child: FailedSubscriptionPurchase(),
                    ),
                    actions: [
                      DashDialogAction(
                        primary: true,
                        label: 'Okay',
                        onPressed: () {
                          Navigator.pop(currentContext);
                          Navigator.pop(currentContext);
                        },
                      ),
                    ],
                  );
              }
            }
          },
        )
      ],
      child: widget.child,
    );
  }
}
