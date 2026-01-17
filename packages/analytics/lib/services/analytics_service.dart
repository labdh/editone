import 'dart:async';
import 'dart:io';

import 'package:analytics/analytics.dart';
import 'package:analytics/enums/analytics_enum.dart';
import 'package:analytics/services/facebook_service.dart';
import 'package:analytics/services/mixpanel_service.dart';
import 'package:analytics/services/posthog_service.dart';
import 'package:analytics/services/session_service.dart';
import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:core/constants/app_constants.dart';
import 'package:core/constants/app_flavour.dart';
import 'package:core/extension/future_extension.dart';
import 'package:core/models/product.dart';
import 'package:core/services/firebase_remote_config.dart';
import 'package:core/services/shared_preference_service.dart';
import 'package:core/utils/app_utils.dart';
import 'package:core/utils/map_utils.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_flavor/flutter_flavor.dart';
import 'package:flutter_udid/flutter_udid.dart';
import 'package:get_it/get_it.dart';
import 'package:installer_info/installer_info.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:store_checker/store_checker.dart';

import 'appsflyer_service.dart';
import 'firebase_events_service.dart';

class AnalyticsService {
  static AnalyticsService? instance;
  bool initialized = false;
  bool installDataSent = false;
  int _patchNumber = 0;
  final prefs = GetIt.instance.get<SharedPreferenceService>();

  late MixpanelEventsService mixpanelEventsService;
  late FirebaseEventService firebaseEventService;
  late FacebookService facebookService;
  late AppsFlyerService appsFlyerService;
  late PosthogEventsService postHogEventsService;

  final Map<String, dynamic> _sessionProperties = {};

  final customFBEventsMap = {
    AnalyticsEvent.reelsAppActivated.name: 'fb_mobile_content_view',
    AnalyticsEvent.reelsAppL1Activated.name: 'fb_mobile_achievement_unlocked',
    AnalyticsEvent.showsAppActivated.name: 'fb_mobile_level_achieved',
    AnalyticsEvent.showsAppL1Activated.name: 'fb_mobile_tutorial_completion',
  };

  List<String> _sentPurchaseEvents = [];

  StreamController<Uri> _deepLinkStreamController = StreamController<Uri>();

  Stream<Uri> get deepLinkStream => _deepLinkStreamController.stream;

  factory AnalyticsService() {
    instance ??= AnalyticsService._internal();
    return instance!;
  }

  AnalyticsService._internal();

  Future<void> init() async {
    mixpanelEventsService = MixpanelEventsService();
    facebookService = FacebookService();
    firebaseEventService = FirebaseEventService();
    postHogEventsService = PosthogEventsService();
    appsFlyerService = AppsFlyerService();

    await Future.wait([
      mixpanelEventsService.init(),
      facebookService.init(),
      firebaseEventService.init(),
      postHogEventsService.init(),
      appsFlyerService.init(),
    ]);

    handleTracking();
    initSessionProperties();
    setSuperProps();
    handleDeeplinkAndInstallConversionData();
  }

  void handleDeeplinkAndInstallConversionData() {
    // AppLinks().stringLinkStream.listen((deeplink) {
    //   Uri uri = Uri.parse(deeplink);
    //   uri = uri.replace(queryParameters: {
    //     ...uri.queryParameters,
    //     AnalyticsTrackingProperties.source.name: DeeplinkSource.appLinks.name,
    //   });
    //   _deepLinkStreamController.add(uri);
    // });

    facebookService.deeplinkStream.listen((deeplink) {
      Uri uri = Uri.parse(deeplink);
      uri = uri.replace(queryParameters: {
        ...uri.queryParameters,
        AnalyticsTrackingProperties.source.name: DeeplinkSource.facebook.name,
      });
    });

    appsFlyerService.deepLinkStream.listen(
      (dp) {
        if (dp.deepLink?.getStringValue('deep_link_sub1') == 'AppToApp') {
          Uri link = Uri.parse(dp.deepLink?.getStringValue('deep_link_sub3') ?? '');
          final deeplinkSub4 = dp.deepLink?.getStringValue('deep_link_sub4'); // referrer user ID
          final deeplinkSub5 = dp.deepLink?.getStringValue('deep_link_sub5'); // referral code
          if (deeplinkSub4 != null && deeplinkSub4.isNotEmpty && deeplinkSub5 != null && deeplinkSub5.isNotEmpty) {
            prefs.setString(SharedPreferenceKey.referrerUserId, deeplinkSub4);
            prefs.setString(SharedPreferenceKey.referralCode, deeplinkSub5);
          }
          if (deeplinkSub4 != null && deeplinkSub5 != null && deeplinkSub4.isNotEmpty && deeplinkSub5.isNotEmpty) {
            AnalyticsService.instance?.sendEvent(AnalyticsEvent.referralDetected, {
              AnalyticsTrackingProperties.deepLink.name: link.toString(),
              AnalyticsTrackingProperties.referrerId.name: deeplinkSub4,
              AnalyticsTrackingProperties.referralCode.name: deeplinkSub5
            });
          }
        }

        String source = DeeplinkSource.unknown.name;
        String? link;
        if (dp.deepLink?.deepLinkValue?.isNotEmpty ?? false) {
          link = dp.deepLink?.deepLinkValue;
          source = DeeplinkSource.appsflyer.name;
        } else if (dp.deepLink?.clickEvent['target_url']?.toString().isNotEmpty ?? false) {
          //Hack for facebook deep-links being captured by appsflyer
          link = Uri.decodeComponent(dp.deepLink?.clickEvent['target_url']?.toString() ?? '');
          source = DeeplinkSource.facebook.name;
        } else if (dp.deepLink?.clickEvent['link']?.toString().isNotEmpty ?? false) {
          link = Uri.decodeComponent(dp.deepLink?.clickEvent['link']?.toString() ?? '');
          source = DeeplinkSource.unknown.name;
        } else if (dp.deepLink?.clickEvent['path']?.toString().isNotEmpty ?? false) {
          link = Uri.decodeComponent(dp.deepLink?.clickEvent['path']?.toString() ?? '');
          source = DeeplinkSource.unknown.name;
        }

        Uri uri = Uri.parse(link ?? '');
        uri = uri.replace(
          queryParameters: {
            ...uri.queryParameters,
            AnalyticsTrackingProperties.source.name: source,
            ...(dp.deepLink?.clickEvent as Map<String, dynamic>).map(
              (key, value) {
                return MapEntry(key, value is! bool ? value : value.toString());
              },
            ),
          },
        );
        _deepLinkStreamController.add(uri);
      },
    );

    appsFlyerService.installConversionDataStream.listen(
      (data) async {
        if (kDebugMode) print('LOG:: Got onInstallConversion from AppsFlyer: $data');
        bool isUpdated = false;
        //TODO: Fix this
        // bool isUpdated = await UserRepository().updateUserData(UserData(
        //   userId: FirebaseAuth.instance.currentUser?.uid ?? '',
        //   installData: data['payload'],
        //   appsflyerUid:
        //       await AppsFlyerService.instance?.appsflyerSdk.getAppsFlyerUID(),
        // ));
        bool isFirstLaunch = data['payload']['is_first_launch'] == true;
        String deepLinkValue = data['payload']['deep_link_value']?.toString() ?? '';
        bool isNonOrganic = data['payload']['af_status'] == 'Non-organic';
        if (Platform.isIOS && isFirstLaunch && isNonOrganic && deepLinkValue != '') {
          Uri uri = Uri.parse(deepLinkValue);
          uri = uri.replace(queryParameters: {
            ...uri.queryParameters,
            AnalyticsTrackingProperties.source.name: DeeplinkSource.appsflyer.name,
            AnalyticsTrackingProperties.isDeferred.name: true,
          });
          _deepLinkStreamController.add(uri);
        }
        //TODO: On user data update, refresh home screen etc,

        var installTime = data['payload']?['install_time']?.toString() ?? '';
        MixpanelEventsService.instance?.setFirstAppOpenDate(installTime);
        if (!installDataSent) {
          AnalyticsService.instance?.sendEvent(
            AnalyticsEvent.appsFlyerInstall,
            (data as Map<dynamic, dynamic>).flatten().map((key, value) {
              return MapEntry(key.toString(), value);
            }),
          );
          installDataSent = true;
        }
      },
    );
  }

  Future<void> initSessionProperties() async {
    Future<String> uuid = FlutterUdid.udid;
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();

    final installationSourceFuture = StoreChecker.getSource;
    final appVersionFuture = PackageInfo.fromPlatform();
    final installerInfoFuture = getInstallerInfo();

    final List<dynamic> futureResults =
        await Future.wait([installationSourceFuture, appVersionFuture, installerInfoFuture]);
    final Source installationSource = futureResults[0] as Source;
    final PackageInfo appVersion = futureResults[1] as PackageInfo;
    final InstallerInfo? installerInfo = futureResults[2] as InstallerInfo?;

    if (Platform.isIOS) {
      var iosInfo = await deviceInfo.iosInfo;
      _sessionProperties[AnalyticsTrackingProperties.isPhysical.name] = iosInfo.isPhysicalDevice;
    } else if (Platform.isAndroid) {
      var androidInfo = await deviceInfo.androidInfo;
      _sessionProperties[AnalyticsTrackingProperties.isPhysical.name] = androidInfo.isPhysicalDevice;
    }
    _sessionProperties[AnalyticsTrackingProperties.store.name] = installationSource.toString();
    _sessionProperties[AnalyticsTrackingProperties.installerName.name] = installerInfo?.installerName ?? '';
    _sessionProperties[AnalyticsTrackingProperties.installer.name] = installerInfo?.installer.toString() ?? '';
    _sessionProperties[AnalyticsTrackingProperties.appVersion.name] = AppVersion(appVersion.version).toInt();
    _sessionProperties[AnalyticsTrackingProperties.deviceUID.name] = await uuid;

    initialized = true;
  }

  void setDeviceId() async {}

  void handleTracking() async {
    final flavor = FlavorConfig.instance.variables[AppConstants.flavor.name]!;
    if (kDebugMode || flavor == AppFlavour.development.name) {
      appsFlyerService.disableEvent();
      firebaseEventService.disableEvent();
      facebookService.disableEvent();
      postHogEventsService.disableEvents();

      facebookService.facebookAppEvents.setAdvertiserTracking(enabled: false);
      facebookService.facebookAppEvents.setAutoLogAppEventsEnabled(false);

      firebaseEventService.firebaseAnalytics.setAnalyticsCollectionEnabled(false);
      appsFlyerService.appsflyerSdk.setDisableAdvertisingIdentifiers(true);
    } else if (Platform.isIOS) {
      bool fbAutoLogEvents = FirebaseRemoteConfigService().getBool(FirebaseRemoteConfigKeys.fbAutoLogEventsIOS.name);

      TrackingStatus authorizationStatus = await AppTrackingTransparency.trackingAuthorizationStatus;
      if (authorizationStatus == TrackingStatus.authorized || authorizationStatus == TrackingStatus.notSupported) {
        facebookService.facebookAppEvents.setAdvertiserTracking(enabled: true);
        facebookService.facebookAppEvents.setAutoLogAppEventsEnabled(fbAutoLogEvents);
        firebaseEventService.firebaseAnalytics.setAnalyticsCollectionEnabled(true);
        appsFlyerService.appsflyerSdk.setDisableAdvertisingIdentifiers(false);
        appsFlyerService.appsflyerSdk.disableSKAdNetwork(false);
      } else {
        facebookService.facebookAppEvents.setAdvertiserTracking(enabled: false);
        facebookService.facebookAppEvents.setAutoLogAppEventsEnabled(fbAutoLogEvents);
        firebaseEventService.firebaseAnalytics.setAnalyticsCollectionEnabled(false);
        appsFlyerService.appsflyerSdk.setDisableAdvertisingIdentifiers(true);
        appsFlyerService.appsflyerSdk.disableSKAdNetwork(true);
      }
    } else {
      bool fbAutoLogEvents =
          FirebaseRemoteConfigService().getBool(FirebaseRemoteConfigKeys.fbAutoLogEventsAndroid.name);
      facebookService.facebookAppEvents.setAdvertiserTracking(enabled: true);
      facebookService.facebookAppEvents.setAutoLogAppEventsEnabled(fbAutoLogEvents);
      firebaseEventService.firebaseAnalytics.setAnalyticsCollectionEnabled(true);
      postHogEventsService.enableEvents();
    }
  }

  Future<void> flush() async {
    await mixpanelEventsService.flush();
  }

  Map<String, dynamic> get sessionProperties {
    _sessionProperties[AnalyticsTrackingProperties.sessionId.name] = SessionService().sessionId;
    return _sessionProperties;
  }

  Future<void> customEventsTrigger({
    required String eventName,
    required Map<String, dynamic> parameters,
  }) async {
    final fbEventName = customFBEventsMap[eventName];
    if (fbEventName != null) await facebookService.logEvent(name: fbEventName);
  }

  Future<void> sendStringEvent(
    String eventName,
    Map<String, dynamic> parameters, {
    bool mixpanelOnly = false,
    bool sendToUxCam = false,
  }) async {
    SessionService().extend();

    final futures = <Future<void>>[];

    parameters = parameters.map((key, value) {
      if (value is String || value is int || value is double || value is bool || value == null || value is DateTime) {
        return MapEntry(key, value);
      }
      return MapEntry(key, value.toString());
    });
    parameters.addAll(sessionProperties);

    if (eventName == AnalyticsEvent.touchEvent.name) {
      debugPrint('Touch Event ${parameters['name']} $parameters');
    } else {
      debugPrint('Analytics Event: $eventName $parameters');
    }

    // send to Mixpanel
    futures.add(mixpanelEventsService.event(
      name: eventName,
      properties: parameters,
    ));
    if (mixpanelOnly) return;

    // send to Firebase
    futures.add(firebaseEventService.logEvent(
      name: eventName,
      parameters: parameters,
    ));
    // send to Facebook
    futures.add(facebookService.logEvent(
      name: eventName,
    ));

    final appsFlyerFuture = appsFlyerService.logEvent(
      name: eventName,
      parameters: parameters,
    );

    futures.add(appsFlyerFuture);
    appsFlyerFuture.then((value) {
      if (value == false) {
        logAppsFlyerFailedEvent(eventName, parameters);
      }
    });

    futures.add(customEventsTrigger(
      eventName: eventName,
      parameters: parameters,
    ));

    await Future.wait(futures);
  }

  Future<void> sendEvent(
    AnalyticsEvent eventName,
    Map<String, dynamic> parameters, {
    bool mixpanelOnly = false,
  }) async {
    sendStringEvent(
      eventName.name,
      parameters,
      mixpanelOnly: mixpanelOnly,
    );
  }

  Future<void> timedEvent(AnalyticsTimedEvent eventName) async {
    if (kDebugMode) {
      print('Analytics Timed Event Start: ${eventName.name}');
    }

    // send to Mixpanel
    mixpanelEventsService.timedEvent(
      name: eventName.name,
    );
  }

  Future<void> trackTimedEvent(AnalyticsTimedEvent eventName, Map<String, dynamic> parameters) async {
    if (kDebugMode) {
      print('Analytics Track Timed Event: ${eventName.name} $parameters');
    }
    parameters.addAll(sessionProperties);

    // send to Mixpanel
    mixpanelEventsService.trackTimedEvent(
      name: eventName.name,
      properties: parameters,
    );
  }

  void logDeveloperEvent({required DevAnalyticEvents eventName, required Map<String, dynamic> parameters}) {
    if (kDebugMode) {
      if (eventName == DevAnalyticEvents.apiCall) {
        print('Analytics Dev Event: ${eventName.name} {${parameters['method']} ${parameters['path']}');
      } else if (eventName == DevAnalyticEvents.screenLoad) {
        print('Analytics Dev Event: ${eventName.name} {${parameters}}');
      } else {
        print('Analytics Dev Event: ${eventName.name}');
      }
    }
    postHogEventsService.capture(
      eventName: eventName.name,
      properties: parameters,
    );
  }

  void logAppsFlyerFailedEvent(String eventName, Map<String, dynamic> parameters) async {
    mixpanelEventsService.event(
      name: AnalyticsEvent.appsFlyerEventFailure.name,
      properties: {
        AnalyticsTrackingProperties.name.name: eventName,
        ...parameters,
      },
    );
  }

  void setSessionProps(Map<String, dynamic> props) {
    _sessionProperties.addAll(props);
  }

  void setProfileProps(User user) async {
    mixpanelEventsService.registerUserProfile(user: user);
  }

  void setSuperProps() {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    mixpanelEventsService.setSuperProps(user, _patchNumber);
    firebaseEventService.setUserAndSuperProperties(user, _patchNumber);
    facebookService.setUserAndSuperProperties(user, _patchNumber);
    appsFlyerService.setUserAndSuperProperties(user, _patchNumber);
    postHogEventsService.setUserAndSuperProperties(user, _patchNumber);
  }

  void sendAppOpenEvent({
    required AppOpenSource source,
    bool isFirstLaunch = false,
  }) async {
    sendEvent(AnalyticsEvent.appOpen, {
      AnalyticsTrackingProperties.source.name: source.name,
    });

    if (isFirstLaunch) {
      sendEvent(AnalyticsEvent.firstTimeLaunch, {});
    }
  }

  void sendAppCloseEvent() {
    AnalyticsService.instance?.logDeveloperEvent(eventName: DevAnalyticEvents.appClose, parameters: {});
    AnalyticsService.instance?.flush();
  }

  Future<String?> getFacebookAnonymousId() {
    return facebookService.getAnonymousId();
  }

  Future<void> logInitCheckout(
      {required double amount,
      required String productId,
      required String currency,
      required Map<String, dynamic> parameters}) async {
    if (kDebugMode) {
      print('Analytics logInitCheckout Event');
    }
    parameters.addAll(sessionProperties);

    // send to Mixpanel
    mixpanelEventsService.event(
      name: AnalyticsEvent.initiateCheckout.name,
      properties: parameters,
    );

    final futures = <Future<void>>[];

    futures.add(facebookService.facebookAppEvents.logInitiatedCheckout(
      totalPrice: amount,
      currency: currency,
      contentId: productId,
      numItems: 1,
    ));

    futures.add(firebaseEventService.logEvent(
      name: AnalyticsEvent.initiateCheckout.name,
      parameters: parameters,
    ));

    final appsflyerFuture = appsFlyerService.logEvent(name: 'af_initiated_checkout', parameters: {
      'af_content_id': productId,
      'af_quantity': 1,
      ...parameters,
    });

    futures.add(appsflyerFuture);
    appsflyerFuture.then((value) {
      if (value == false) {
        logAppsFlyerFailedEvent('af_initiated_checkout', parameters);
      }
    });

    await Future.wait(futures);
  }

  Future<void> logPurchase({
    required double amount,
    required String productId,
    required String currency,
    required String orderId,
    required Map<String, dynamic> parameters,
    ProductType productType = ProductType.consumable,
  }) async {
    //Filter out duplicate events by orderId

    if (_sentPurchaseEvents.contains(orderId)) return;
    _sentPurchaseEvents.add(orderId);

    if (kDebugMode) {
      print('Analytics logPurchase Event');
    }

    parameters.addAll(sessionProperties);

    final futures = <Future<void>>[];

    // send to Mixpanel
    futures.add(mixpanelEventsService.event(
      name: AnalyticsEvent.paymentSuccess.name,
      properties: parameters,
    ));

    mixpanelEventsService.mixpanel.getPeople().trackCharge(amount);
    // fetch dollars, fall back native

    futures.add(firebaseEventService.logEvent(
      name: AnalyticsEvent.paymentSuccess.name,
      parameters: parameters,
    ));

    if (productId.isNotEmpty && FlavorConfig.instance.name == AppFlavour.production.name) {
      //Check if product id is empty (promo codes)
      //If environment is dev
      //Or if event for this product id has already been sent (Multiple events fired in case of payment restored)

      Future<bool?>? appsFlyerFuture;
      if (productType == ProductType.consumable) {
        appsFlyerFuture = appsFlyerService.logEvent(name: 'af_purchase', parameters: {
          'af_currency': currency,
          'af_content_id': productId,
          'af_revenue': amount.toString(),
          'af_quantity': 1,
          ...parameters
        });

        appsFlyerFuture.then((value) {
          if (value == false) {
            logAppsFlyerFailedEvent('af_purchase', parameters);
          }
        });
        futures.add(appsFlyerFuture.toVoid());
      } else {
        appsFlyerFuture = appsFlyerService.logEvent(name: 'af_subscribe', parameters: {
          'af_currency': currency,
          'af_subscription_id': orderId,
          'af_revenue': amount.toString(),
          ...parameters
        });
        appsFlyerFuture.then((value) {
          if (value == false) {
            logAppsFlyerFailedEvent('af_subscribe', parameters);
          }
        });
        futures.add(appsFlyerFuture.toVoid());
      }

      final key = Platform.isIOS
          ? FirebaseRemoteConfigKeys.fbAutoLogEventsIOS
          : FirebaseRemoteConfigKeys.fbAutoLogEventsAndroid;

      final fbAutoLogEvents = FirebaseRemoteConfigService().getBool(key.name);

      parameters.remove(AnalyticsTrackingProperties.sessionId.name);

      if (!fbAutoLogEvents) {
        if (productType == ProductType.consumable) {
          futures.add(facebookService.facebookAppEvents.logPurchase(
            amount: amount,
            currency: currency,
          ));
        } else {
          futures.add(facebookService.facebookAppEvents.logSubscribe(
            price: amount,
            currency: currency,
            orderId: orderId,
          ));
        }
      }
    }

    await Future.wait(futures);
  }
}
