import 'dart:io';

import 'package:analytics/enums/analytics_enum.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseEventService {
  late FirebaseAnalytics firebaseAnalytics;
  static FirebaseEventService? _instance;
  bool _disableEvent = false;

  factory FirebaseEventService() {
    _instance ??= FirebaseEventService._internal();
    return _instance!;
  }

  FirebaseEventService._internal();

  Future<void> init() async {
    firebaseAnalytics = FirebaseAnalytics.instance;
  }

  // Use this function to set the user
  void setUser(User user) {
    firebaseAnalytics.setUserId(id: user.uid);
  }

  void setUserAndSuperProperties(User user, int patchNumber) {
    setUser(user);
    setSuperProperties(user, patchNumber);

    if (Platform.isIOS) {
      if (user.email != null && user.email!.isNotEmpty) {
        firebaseAnalytics.initiateOnDeviceConversionMeasurementWithEmailAddress(user.email!);
      }
      if (user.phoneNumber != null && user.phoneNumber!.isNotEmpty) {
        firebaseAnalytics.initiateOnDeviceConversionMeasurementWithPhoneNumber(user.phoneNumber!);
      }
    }
  }

  void setSuperProperties(User user, int patchNumber) {
    final String uniqueId = user.uid;
    final String name = user.displayName ?? '';
    final String phoneNumber = user.phoneNumber ?? '';
    final String email = user.email ?? '';
    final bool isAnonymous = user.isAnonymous;
    firebaseAnalytics.setUserProperty(name: AnalyticsSuperProperties.userId.name, value: uniqueId);
    firebaseAnalytics.setUserProperty(name: AnalyticsSuperProperties.userEmail.name, value: email);
    firebaseAnalytics.setUserProperty(name: AnalyticsSuperProperties.phoneNumber.name, value: phoneNumber);
    firebaseAnalytics.setUserProperty(name: AnalyticsSuperProperties.userName.name, value: name);
    firebaseAnalytics.setUserProperty(name: AnalyticsSuperProperties.isAnonymous.name, value: isAnonymous.toString());
    firebaseAnalytics.setUserProperty(name: AnalyticsSuperProperties.patchNumber.name, value: patchNumber.toString());
  }

  void disableEvent() {
    _disableEvent = true;
  }

// Use this function to log the events
  Future<void> logEvent({required String name, Map<String, dynamic>? parameters}) async {
    if (_disableEvent) return;
    // Replace null values with empty strings
    final sanitizedParameters = parameters?.map((key, value) => MapEntry(key, value?.toString() ?? ''));

    await firebaseAnalytics.logEvent(
      name: name,
      parameters: sanitizedParameters,
    );
  }
}
