import 'dart:io';

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:core/services/shared_preference_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:get_it/get_it.dart';

import '../services/analytics_service.dart';
import '../services/appsflyer_service.dart';

Future<bool> shouldAskForATT(BuildContext context) async {
  if (!Platform.isIOS) {
    return false;
  }

  TrackingStatus authorizationStatus = await AppTrackingTransparency.trackingAuthorizationStatus;

  if (authorizationStatus == TrackingStatus.authorized ||
      authorizationStatus == TrackingStatus.restricted ||
      authorizationStatus == TrackingStatus.notSupported) {
    return false;
  }

  if (authorizationStatus == TrackingStatus.denied) {
    return false;
  }

  final sp = GetIt.instance<SharedPreferenceService>();
  final numATTDialogsShown = sp.getInt(SharedPreferenceKey.numATTDialogsShown, defaultValue: 0) ?? 0;

  if (numATTDialogsShown <= 1) {
    return true;
  }
  return false;
}

Future<void> askAtt() async {
  if (!Platform.isIOS) return;

  TrackingStatus authorizationStatus = await AppTrackingTransparency.trackingAuthorizationStatus;

  if (authorizationStatus == TrackingStatus.notDetermined) {
    authorizationStatus = await AppTrackingTransparency.requestTrackingAuthorization();
    AnalyticsService.instance?.handleTracking();
    AppsFlyerService.instance?.appsflyerSdk.setCustomerUserId(FirebaseAuth.instance.currentUser?.uid ?? '');
  }
}
