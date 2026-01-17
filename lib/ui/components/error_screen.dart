import 'package:analytics/analytics.dart';
import 'package:analytics/services/analytics_service.dart';
import 'package:component_library/component_library.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../models/enums/positions.dart';

enum ErrorScreenType {
  serverError,
  noInternet,
  notFound,
}

class ErrorScreen extends StatefulWidget {
  final void Function()? retryFunction;
  final String? customError;
  final Position source;
  final ErrorScreenType errorScreenType;

  const ErrorScreen({
    super.key,
    required this.retryFunction,
    this.customError,
    required this.source,
    required this.errorScreenType,
  });

  @override
  State<ErrorScreen> createState() => _ErrorScreenState();
}

class _ErrorScreenState extends State<ErrorScreen> {
  @override
  void initState() {
    super.initState();
    AnalyticsService.instance?.sendEvent(
      AnalyticsEvent.errorScreen,
      {},
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF030303),
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 36.0, vertical: 16.0),
                  child: Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      SvgPicture.asset(
                        'assets/svg/server_error.svg',
                        height: 240,
                      ),
                      Container(
                          height: 240,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                // Start from the bottom
                                end: Alignment.topCenter,
                                // End at the center
                                colors: [
                                  Colors.black, //
                                  Colors.black, // Black at the bottom
                                  Colors.transparent, // Transparent at the mid
                                ],
                                stops: [
                                  0.0,
                                  0.2,
                                  1.0
                                ]),
                            borderRadius: BorderRadius.only(
                              bottomRight: Radius.circular(AppBorder.m),
                              topLeft: Radius.circular(AppBorder.m),
                            ),
                          ),
                          child: Container()),
                    ],
                  )),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 36.0, vertical: 16.0),
                child: Column(
                  children: [
                    Text(
                      "Guess the server's having a 'day'. Engineers are on it.",
                      style: AppText.body1,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Check back in a bit',
                      style: AppText.body1,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              if (widget.retryFunction != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 36.0, vertical: 16.0),
                  child: SizedBox(
                    width: 120,
                    child: DashButton(
                      label: 'Retry',
                      onPressed: () => widget.retryFunction?.call(),
                      name: AnalyticsEvent.retry,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
