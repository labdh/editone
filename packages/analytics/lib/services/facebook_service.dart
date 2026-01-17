import 'dart:async';
import 'dart:io';

import 'package:facebook_app_events/facebook_app_events.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_facebook_app_links/flutter_facebook_app_links.dart';

class FacebookService {
  late FacebookAppEvents facebookAppEvents;
  static FacebookService? _instance;
  bool _disableEvent = false;

  StreamController<String> _deeplinkController = StreamController<String>();

  Stream<String> get deeplinkStream => _deeplinkController.stream;

  factory FacebookService() {
    _instance ??= FacebookService._internal();
    return _instance!;
  }

  FacebookService._internal() {}

  Future<void> init() async {
    facebookAppEvents = FacebookAppEvents();
    String? deepLinkUrl = await FlutterFacebookAppLinks.initFBLinks();
    if (Platform.isIOS) deepLinkUrl = await FlutterFacebookAppLinks.getDeepLink();
    debugPrint("LOG:: FacebookService deepLinkUrl $deepLinkUrl");
    _deeplinkController.add(deepLinkUrl);
  }

  // Use this function to set the user
  void setUser(User user) {
    facebookAppEvents.setUserID(user.uid);
  }

  void setUserAndSuperProperties(User user, int patchNumber) {
    facebookAppEvents.clearUserData();
    facebookAppEvents.clearUserID();
    setUser(user);
    setSuperProperties(user, patchNumber);
  }

  void setSuperProperties(User user, int patchNumber) {
    facebookAppEvents.setUserData(
      email: user.email,
      firstName: user.displayName,
      lastName: user.displayName,
      phone: user.phoneNumber,
    );
  }

  void disableEvent() {
    _disableEvent = true;
  }

  // Use this function to log the events
  Future<void> logEvent({required String name}) async {
    if (_disableEvent) return;
    await facebookAppEvents.logEvent(
      name: name,
    );
  }

  Future<String?> getAnonymousId() {
    return facebookAppEvents.getAnonymousId();
  }
}
