import 'package:analytics/analytics.dart';
import 'package:core/constants/app_variable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_flavor/flutter_flavor.dart';
import 'package:mixpanel_flutter/mixpanel_flutter.dart';

class MixpanelEventsService {
  late Mixpanel mixpanel;
  static MixpanelEventsService? instance;
  bool _disableEvent = false;

  factory MixpanelEventsService() {
    instance ??= MixpanelEventsService._internal();
    return instance!;
  }

  MixpanelEventsService._internal();

  void registerSuperProperties(User? user, int patchNumber) {
    final String uniqueId = user?.uid ?? '';
    final String name = user?.displayName ?? '';
    final String email = user?.email ?? '';
    final bool isAnonymous = user?.isAnonymous ?? true;
    final bool phoneNumber = user?.phoneNumber != null;
    mixpanel.registerSuperProperties({
      AnalyticsSuperProperties.userId.name: uniqueId,
      AnalyticsSuperProperties.phoneNumber.name: phoneNumber,
      AnalyticsSuperProperties.userEmail.name: email,
      AnalyticsSuperProperties.userName.name: name,
      AnalyticsSuperProperties.isAnonymous.name: isAnonymous,
      AnalyticsSuperProperties.patchNumber.name: patchNumber,
    });
  }

  // flush the events
  Future<void> flush() async {
    await mixpanel.flush();
  }

  void setSuperProps(User? user, int patchNumber) {
    registerSuperProperties(user, patchNumber);
    registerUserProfile(user: user);
  }

  Future<void> init() async {
    final mixpanelToken = FlavorConfig.instance.variables[AppVariable.mixpanelToken.name] as String;
    mixpanel = await Mixpanel.init(mixpanelToken, trackAutomaticEvents: true);
  }

  void registerUserProfile({User? user}) async {
    if (user != null) {
      String distinctId = user.uid;
      mixpanel.identify(distinctId);
      mixpanel.getPeople().set('\$name', user.displayName);
      mixpanel.getPeople().set('\$email', user.email);
      mixpanel.getPeople().set('\$avatar', user.photoURL);
      mixpanel.getPeople().set('\$phone', user.phoneNumber);
    }
  }

  void setFirstAppOpenDate(String installTime) async {
    mixpanel.getPeople().setOnce('\$first_app_open_date', installTime);
  }

  void disableEvent() {
    _disableEvent = true;
  }

  Future<void> resetUser() async {
    await mixpanel.reset();
  }

  Future<void> event({required String name, Map<String, dynamic>? properties}) async {
    if (_disableEvent) return;
    await mixpanel.track(name, properties: properties);
  }

  void timedEvent({required String name}) async {
    if (_disableEvent) return;
    mixpanel.timeEvent(name);
  }

  Future<void> trackTimedEvent({required String name, Map<String, dynamic>? properties}) async {
    if (_disableEvent) return;
    await mixpanel.track(name, properties: properties);
  }

  Future<String?> getMixpanelDistinctId() async {
    return await mixpanel.getDistinctId();
  }
}
