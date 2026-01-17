import 'dart:developer';

import 'package:analytics/enums/analytics_enum.dart';
import 'package:analytics/services/analytics_service.dart';
import 'package:core/models/base_enum.dart';
import 'package:flutter/material.dart';
import 'package:visibility_detector/visibility_detector.dart';

abstract class BasePage extends StatefulWidget {
  const BasePage({super.key});
}

abstract class BaseState<Page extends BasePage> extends State<Page> {
  BaseEnum screenName();

  String screenTitle() => screenName().name.toLowerCase();

  bool showAppBar() => true;

  bool showBottomNavigationBar() => true;
}

mixin BasicPage<Page extends BasePage> on BaseState<Page> {
  bool loaded = false;
  final startTime = DateTime.now();

  void screenLoaded() {
    if (loaded) return;
    loaded = true;

    final endTime = DateTime.now();
    final duration = endTime.difference(startTime);

    AnalyticsService.instance?.sendEvent(
      AnalyticsEvent.screenLoad,
      {
        AnalyticsTrackingProperties.screenName.name: screenName().name,
        AnalyticsTrackingProperties.duration.name: duration.inMilliseconds,
      },
    );
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    try {
      return VisibilityDetector(
        key: Key(screenName().name),
        onVisibilityChanged: (VisibilityInfo visibilityInfo) {
          if (visibilityInfo.visibleFraction == 1.0) {
            //  AnalyticsService.instance?.sendEvent(
            //    AnalyticsEvents.screenVisible,
            //    {AnalyticsTrackingProperties.screenName.name: screenName()},
            //  );
          }
        },
        child: pageBody(),
      );
    } on Exception {
      log('Caught exception $Exception while rendering ${screenName()}');
      return errorPage();
    } catch (error, stackTrace) {
      log('Caught error', error: error, stackTrace: stackTrace);
      return errorPage();
    }
  }

  Widget pageBody();

  Widget errorPage() {
    // AnalyticsService.instance?.sendEvent(
    //   AnalyticsEvents.errorPage,
    //   {AnalyticsTrackingProperties.screenName.name: screenName()},
    // );
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: const Text(
          'Error!',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: const Center(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Text(
                'We apologise for the inconvenience caused. Please try again in some time.',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
