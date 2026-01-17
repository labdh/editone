import 'dart:async';
import 'dart:io';

import 'package:analytics/enums/analytics_enum.dart';
import 'package:appsflyer_sdk/appsflyer_sdk.dart';
import 'package:core/constants/app_variable.dart';
import 'package:core/core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_flavor/flutter_flavor.dart';
import 'package:retry/retry.dart';

class AppsFlyerService {
  static AppsFlyerService? instance;
  late AppsflyerSdk appsflyerSdk;
  bool _disableEvent = false;

  Map<String, dynamic> superProperties = {};

  final StreamController<DeepLinkResult> _deepLinkStreamController = StreamController<DeepLinkResult>();

  Stream<DeepLinkResult> get deepLinkStream => _deepLinkStreamController.stream;

  final StreamController<dynamic> _installConversionDataStreamController = StreamController<dynamic>();

  Stream<dynamic> get installConversionDataStream => _installConversionDataStreamController.stream;

  factory AppsFlyerService() {
    instance ??= AppsFlyerService._internal();
    return instance!;
  }

  AppsFlyerService._internal();

  Future<String?> getAppsFlyerUID() async {
    return await appsflyerSdk.getAppsFlyerUID();
  }

  Future<void> init() async {
    final appsFlyerSdkKey = FlavorConfig.instance.variables[AppVariable.appFlyerSdkKey.name] as String;
    final appleAppId = FlavorConfig.instance.variables[AppVariable.appleAppId.name] as String;
    final appInviteOneLink = FlavorConfig.instance.variables[AppVariable.appInviteOneLink.name] as String;
    AppsFlyerOptions appsFlyerOptions = AppsFlyerOptions(
      afDevKey: appsFlyerSdkKey,
      appId: appleAppId,
      showDebug: true,
      timeToWaitForATTUserAuthorization: Platform.isAndroid ? 1 : 18,
      appInviteOneLink: appInviteOneLink,
      disableAdvertisingIdentifier: false,
      manualStart: false,
      disableCollectASA: false,
    );
    appsflyerSdk = AppsflyerSdk(appsFlyerOptions);
    if (FirebaseAuth.instance.currentUser != null) {
      setUser(FirebaseAuth.instance.currentUser!);
    } else {
      appsflyerSdk.waitForCustomerUserId(true);
    }
    appsflyerSdk.onDeepLinking((DeepLinkResult dp) async {
      debugPrint('LOG:: AppsFlyerService on Deep Linking $dp');
      if (dp.status == Status.FOUND) {
        if (dp.deepLink != null) {
          _deepLinkStreamController.add(dp);
        }
      }
    });
    appsflyerSdk.onInstallConversionData(
      (dynamic data) {
        debugPrint("LOG:: AppsFlyerService on Install Conversion Data $data");
        _installConversionDataStreamController.add(data);
      },
    );

    appsflyerSdk.initSdk(
      registerConversionDataCallback: true,
      registerOnAppOpenAttributionCallback: true,
      registerOnDeepLinkingCallback: true,
    );
    appsflyerSdk.setAdditionalData({'userId:': FirebaseAuth.instance.currentUser?.uid});

    appsflyerSdk.startSDK();
  }

  void disableEvent() {
    _disableEvent = true;
  }

  void setUser(User user) async {
    appsflyerSdk.setCustomerUserId(user.uid);
  }

  void setSuperProperties(User? user, int patchNumber) {
    final String uniqueId = user?.uid ?? '';
    final String name = user?.displayName ?? '';
    final String email = user?.email ?? '';
    final String phoneNumber = user?.phoneNumber ?? '';
    final bool isAnonymous = user?.isAnonymous ?? true;
    superProperties = {
      AnalyticsSuperProperties.userId.name: uniqueId,
      AnalyticsSuperProperties.userEmail.name: email,
      AnalyticsSuperProperties.userName.name: name,
      AnalyticsSuperProperties.phoneNumber.name: phoneNumber,
      AnalyticsSuperProperties.isAnonymous.name: isAnonymous,
      AnalyticsSuperProperties.patchNumber.name: patchNumber
    };
  }

  void setUserAndSuperProperties(User user, int patchNumber) {
    setUser(user);
    setSuperProperties(user, patchNumber);
  }

  Future<bool?> logEvent({required String name, Map<String, dynamic>? parameters}) async {
    if (_disableEvent) return null;

    final Map<String, dynamic> params = {
      ...?parameters,
      ...superProperties,
    };

    final res = await retry(
      () async {
        bool? result = await appsflyerSdk.logEvent(name, params);
        if (result != true) {
          throw Exception('Failed to log event: $name');
        }
        return result;
      },
      delayFactor: const Duration(milliseconds: 250),
      maxDelay: const Duration(seconds: 1),
      maxAttempts: 10,
    );

    return res ?? false;
  }

  Future<String> createShareLink({
    required String link,
    required String imageUrl,
    required String title,
    required String description,
    required String source,
    String? referralCode,
  }) async {
    Completer<String> completer = Completer();
    appsflyerSdk.generateInviteLink(
        AppsFlyerInviteLinkParams(
          referrerName: FirebaseAuth.instance.currentUser?.uid ?? '',
          channel: 'User_invite',
          baseDeepLink: link,
          customerID: FirebaseAuth.instance.currentUser?.uid,
          campaign: 'AppToApp',
          customParams: {
            'is_retargeting': 'true',
            'pid': 'User_invite',
            'deep_link_sub1': 'AppToApp',
            'deep_link_sub2': 'User_invite',
            'deep_link_sub3': link,
            'deep_link_sub4': FirebaseAuth.instance.currentUser?.uid ?? '',
            'deep_link_sub5': referralCode ?? '',
            'deep_link_sub6': source,
            'af_c_id': 'AppToApp',
            'c': 'AppToApp',
            'deepLink': link,
            'deep_link_value': link,
            'af_og_image': imageUrl,
            'af_web_dp': link,
            'af_og_title': title,
            'af_og_description': description.length >= 300 ? '${description.substring(0, 297)}...' : description,
            'af_dp': 'app://dashreels${Uri.parse(link).path}'
          },
        ), (link) {
      completer.complete(link['payload']['userInviteURL'].toString());
    }, (err) {
      logger.e(
        'Failed to create share link',
        error: err,
      );
      completer.completeError(Exception('Failed to create share link'));
    });
    return completer.future;
  }
}
