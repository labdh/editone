import 'package:component_library/component_library.dart';
import 'package:core/models/show.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:reels/bloc/iap_bloc/iap_bloc.dart';
import 'package:reels/utils/widget_utils.dart';

import 'components/payment_failure.dart';
import 'components/payment_loader.dart';
import 'components/payment_processing.dart';
import 'components/payment_success.dart';

class ProcessingOverlay extends StatefulWidget {
  const ProcessingOverlay({super.key});

  @override
  State<ProcessingOverlay> createState() => _ProcessingOverlayState();
}

class _ProcessingOverlayState extends State<ProcessingOverlay> with SingleTickerProviderStateMixin {
  late final IAPBloc _iapBloc;

  bool book = false;
  Show? show;

  @override
  void dispose() {
    _iapBloc.add(IAPRefreshEvent());
    super.dispose();
  }

  @override
  void initState() {
    _iapBloc = BlocProvider.of<IAPBloc>(context);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<IAPBloc, IAPState>(
      listener: (context, state) {
        if (state is! IAPAvailableState || state.currentPurchaseState == IAPPurchaseState.cancelled) {
          Navigator.pop(context);
        } else if (state.currentPurchaseState == IAPPurchaseState.completed ||
            state.currentPurchaseState == IAPPurchaseState.error ||
            state.currentPurchaseState == IAPPurchaseState.pending) {}
      },
      buildWhen: (previous, current) {
        return !(current is IAPAvailableState && current.currentPurchaseState == IAPPurchaseState.ready);
      },
      builder: (context, state) {
        if (state is! IAPAvailableState) {
          return Container();
        }
        return Material(
          key: const GlobalObjectKey('processing_overlay'),
          color: Colors.transparent,
          child: Container(
            height: MediaQuery.sizeOf(context).height,
            width: MediaQuery.sizeOf(context).width,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  AppColor.baseBlack.withOpacity(0.5),
                  Colors.transparent,
                ],
              ),
            ),
            child: switch (state.currentPurchaseState) {
              IAPPurchaseState.initiated => PaymentLoader(),
              IAPPurchaseState.verifying => PaymentLoader(),
              IAPPurchaseState.pending => PaymentProcessing(),
              IAPPurchaseState.error => PaymentFailure(),
              IAPPurchaseState.completed => PaymentSuccess(
                  amount: state.currentProduct?.totalCoins ?? -1,
                ),
              _ => Container()
            },
          ),
        );
      },
    );
  }
}

void showProcessingOverlay(BuildContext context) {
  if (getWidgetPosition(GlobalObjectKey('processing_overlay')) != null) return;

  showDialog<void>(
    context: context,
    builder: (BuildContext context) => const ProcessingOverlay(),
  );
}
