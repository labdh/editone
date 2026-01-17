import 'dart:async';
import 'dart:math';

import 'package:component_library/constants/color_style.dart';
import 'package:component_library/constants/spacing_style.dart';
import 'package:component_library/constants/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:reels/bloc/iap_bloc/iap_bloc.dart';

class PaymentLoader extends StatefulWidget {
  const PaymentLoader({super.key});

  @override
  State<PaymentLoader> createState() => _PaymentLoaderState();
}

class _PaymentLoaderState extends State<PaymentLoader> {
  //List of different messages to show while payment is being processed
  List<String> messages = [
    'Please wait!',
    'Almost There!',
    'Just a little more time!',
    "We're almost done!",
    'Just a few more seconds!',
  ];
  int messageIndex = 0;
  Timer? timer;

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<IAPBloc, IAPState>(
      listener: (context, state) {
        if (state is IAPAvailableState) {
          if (state.currentPurchaseState == IAPPurchaseState.verifying) {
            setState(() {
              messageIndex = 1;
            });
            timer = Timer.periodic(const Duration(seconds: 5), (timer) {
              setState(() {
                messageIndex = max(1, (messageIndex + 1) % messages.length);
              });
            });
          }
        }
      },
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              messages[messageIndex],
              style: AppText.heading3,
            ),
            SizedBox(height: AppSpacing.m),
            Container(
              color: AppColor.baseBlack,
              child: Center(
                child: CircularProgressIndicator(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
