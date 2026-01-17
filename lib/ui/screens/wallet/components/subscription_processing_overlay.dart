import 'package:component_library/constants/color_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:reels/bloc/subscription_bloc/subscription_cubit.dart';
import 'package:reels/ui/screens/wallet/components/payment_loader.dart';
import 'package:reels/utils/widget_utils.dart';

class SubscriptionProcessingOverlay extends StatefulWidget {
  const SubscriptionProcessingOverlay({super.key});

  @override
  State<SubscriptionProcessingOverlay> createState() => _SubscriptionProcessingOverlayState();
}

class _SubscriptionProcessingOverlayState extends State<SubscriptionProcessingOverlay> {
  late final SubscriptionCubit _subscriptionCubit;

  @override
  void initState() {
    _subscriptionCubit = BlocProvider.of<SubscriptionCubit>(context);
    super.initState();
  }

  @override
  void dispose() {
    _subscriptionCubit.load();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SubscriptionCubit, SubscriptionState>(
        listener: (context, state) {},
        builder: (context, state) {
          return Material(
            key: const GlobalObjectKey('subscription_processing_overlay'),
            color: Colors.transparent,
            child: Container(
              height: MediaQuery.sizeOf(context).height,
              width: MediaQuery.sizeOf(context).width,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    AppColor.baseBlack.withValues(alpha: 0.5),
                    Colors.transparent,
                  ],
                ),
              ),
              child: switch (state.subscriptionPurchaseState) {
                SubscriptionPurchaseState.initiated => PaymentLoader(),
                _ => Container(),
              },
            ),
          );
        });
  }
}

void showSubscriptionProcessingOverlay(BuildContext context) {
  if (getWidgetPosition(GlobalObjectKey('subscription_processing_overlay')) != null) return;

  showDialog<void>(
    context: context,
    builder: (BuildContext context) => const SubscriptionProcessingOverlay(),
  );
}
