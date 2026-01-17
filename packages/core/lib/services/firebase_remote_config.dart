import 'dart:convert';

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/cupertino.dart';

class FirebaseRemoteConfigService {
  factory FirebaseRemoteConfigService() => _instance ??= FirebaseRemoteConfigService._();

  FirebaseRemoteConfigService._() : _remoteConfig = FirebaseRemoteConfig.instance;

  static FirebaseRemoteConfigService? _instance;

  final FirebaseRemoteConfig _remoteConfig;

  String getString(String key) => _remoteConfig.getString(key);

  bool getBool(String key) => _remoteConfig.getBool(key);

  int getInt(String key) => _remoteConfig.getInt(key);

  double getDouble(String key) => _remoteConfig.getDouble(key);

  dynamic getJSON(String key) => jsonDecode(_remoteConfig.getString(key));

  Future<void> _setConfigSettings() async => _remoteConfig.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(minutes: 1),
          minimumFetchInterval: const Duration(hours: 1),
        ),
      );

  Future<void> fetchAndActivate() async {
    try {
      final updated = await _remoteConfig.fetchAndActivate();
      if (updated) {
        debugPrint('The config has been updated.');
      } else {
        debugPrint('The config is not updated.');
      }
    } catch (e, s) {
      // throw DashException(
      //     'Unable to update remote config values'
      //         '\nError :: ${e.toString()}',
      //     dashExceptionType: DashExceptionType.serverError,
      //     debugDataMap: {
      //       'internalStack': s.toString(),
      //     });
    }
  }

  Future<void> _setDefaults() async {
    await _remoteConfig.setDefaults(defaultConfig);
  }

  static Map<String, dynamic> defaultConfig = {
    'reelsAppActivationTimeInSeconds': 15 * 60,
    'reelsAppL1ActivationTimeInSeconds': 30 * 60,
    'reelsAppL2ActivationTimeInSeconds': 60 * 60,
    'reelsActivationTimeInSeconds': 15 * 60,
    'reelsL1ActivationTimeInSeconds': 30 * 60,
    'reelsL2ActivationTimeInSeconds': 60 * 60,
    'showActivationEpisodes': 3,
    'showL1ActivationEpisodes': 10,
    'showL2ActivationEpisodes': 20,
    'sessionTimeout': 300000,
    'viewAllMinShows': 10,
    'reelFinishProgress': 0.90,
    'wDauDurationInSeconds': 30 * 15,
    'showsAppActivationEpisodes': 3,
    'showsAppL1ActivationEpisodes': 10,
    'showsAppL2ActivationEpisodes': 20,
    'adsPrefetchLimit': 3,
    'minShowsInHorizontalList': 5,
    'showAppActivationEpisodes': 3,
    'showAppL1ActivationEpisodes': 10,
    'showAppL2ActivationEpisodes': 20,
    'adsMuted': false,
  };

  Future<void> initialize() async {
    await _setConfigSettings();
    await _setDefaults();
    _setupClient();
  }

  Future<void> _setupClient() async {
    await activate();
    await Future.delayed(const Duration(seconds: 1));
    await fetchAndActivate();
  }

  Future<void> activate() async {
    await _remoteConfig.activate();
  }
}

enum FirebaseRemoteConfigKeys {
  reelsAppActivationTimeInSeconds,
  reelsAppL1ActivationTimeInSeconds,
  reelsAppL2ActivationTimeInSeconds,
  reelsActivationTimeInSeconds,
  reelsL1ActivationTimeInSeconds,
  reelsL2ActivationTimeInSeconds,
  showActivationEpisodes,
  showL1ActivationEpisodes,
  showL2ActivationEpisodes,
  showAppActivationEpisodes,
  showAppL1ActivationEpisodes,
  showAppL2ActivationEpisodes,
  fbAutoLogEventsIOS,
  fbAutoLogEventsAndroid,
  sessionTimeout,
  adsMuted,
  watchTimeUpdateFreqInSeconds,
  enableAppActivityEvents,
  wDauDurationInSeconds,
  bufferingEventIntervalInSeconds,
  viewAllMinShows,
  minShowsInHorizontalList,
  reelFinishProgress,
  adsPrefetchLimit,
}
