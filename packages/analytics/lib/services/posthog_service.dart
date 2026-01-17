import 'package:analytics/enums/analytics_enum.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:posthog_flutter/posthog_flutter.dart';

class PosthogEventsService {
  factory PosthogEventsService() {
    instance ??= PosthogEventsService._internal();
    return instance!;
  }

  PosthogEventsService._internal();

  late Posthog posthog;
  static PosthogEventsService? instance;

  Future<void> init() async {
    posthog = Posthog();
  }

  void setUserAndSuperProperties(
    User? user,
    int? patchNumber,
  ) {
    if (user != null) {
      final distinctId = user.uid;
      final uniqueId = user.uid;
      final name = user.displayName ?? '';
      final email = user.email ?? '';
      final photoUrl = user.photoURL ?? '';
      final isAnonymous = user.isAnonymous;
      final phoneNumber = user.phoneNumber != null;
      final patchNumberString = (patchNumber == null) ? '-1' : patchNumber.toString();
      posthog.identify(
        userId: distinctId,
        userProperties: {
          'name': name,
          'email': email,
          'avatar': photoUrl,
          'phone': phoneNumber,
          AnalyticsSuperProperties.userId.name: uniqueId,
          AnalyticsSuperProperties.phoneNumber.name: phoneNumber,
          AnalyticsSuperProperties.userEmail.name: email,
          AnalyticsSuperProperties.userName.name: name,
          AnalyticsSuperProperties.isAnonymous.name: isAnonymous,
          AnalyticsSuperProperties.patchNumber.name: patchNumberString,
        },
      );
    }
  }

  void enableEvents() async {
    await posthog.enable();
  }

  void disableEvents() async {
    await posthog.disable();
  }

  Future<void> reset() async {
    await posthog.reset();
  }

  void track({required String name}) async {
    posthog.capture(eventName: name);
  }

  Future<void> capture({
    required String eventName,
    required Map<String, dynamic> properties,
  }) async {
    properties.removeWhere((key, value) => value == null);
    final propertiesObject = Map<String, Object>.from(properties);
    await posthog.capture(eventName: eventName, properties: propertiesObject);
  }
}
