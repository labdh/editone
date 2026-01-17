import 'dart:convert';

import 'package:analytics/analytics.dart';
import 'package:analytics/models/analytics_data.dart';
import 'package:analytics/services/analytics_service.dart';
import 'package:analytics/utils/event_utils.dart';
import 'package:collection/collection.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:core/models/reel.dart';
import 'package:core/models/show.dart';
import 'package:core/models/user_properties.dart';
import 'package:core/services/firebase_remote_config.dart';
import 'package:core/services/shared_preference_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:get_it/get_it.dart';
import 'package:reels/bloc/user_bloc/user_bloc.dart';
import 'package:video_player/video_player.dart';

import '../../../models/enums/positions.dart';

mixin ReelAnalytics {
  Show? show;
  Reel? reel;

  bool finishEventSent = false;
  DateTime lastBufferingDebounce = DateTime.now();
  DateTime lastPlaybackDebounce = DateTime.now();

  final Stopwatch foregroundStopwatch = Stopwatch();
  final Stopwatch backgroundStopwatch = Stopwatch();
  final Stopwatch totalStopwatch = Stopwatch();
  final reelFinishProgress = FirebaseRemoteConfigService().getDouble(FirebaseRemoteConfigKeys.reelFinishProgress.name);

  //App based on time
  final reelsAppActivationTime = Duration(
    seconds: FirebaseRemoteConfigService().getInt(FirebaseRemoteConfigKeys.reelsAppActivationTimeInSeconds.name),
  );

  final reelsAppL1ActivationTime = Duration(
    seconds: FirebaseRemoteConfigService().getInt(FirebaseRemoteConfigKeys.reelsAppL1ActivationTimeInSeconds.name),
  );

  final reelsAppL2ActivationTime = Duration(
    seconds: FirebaseRemoteConfigService().getInt(FirebaseRemoteConfigKeys.reelsAppL2ActivationTimeInSeconds.name),
  );

  //Particular show based on time
  final reelActivationTime = Duration(
    seconds: FirebaseRemoteConfigService().getInt(FirebaseRemoteConfigKeys.reelsActivationTimeInSeconds.name),
  );
  final reelL1ActivationTime = Duration(
    seconds: FirebaseRemoteConfigService().getInt(FirebaseRemoteConfigKeys.reelsL1ActivationTimeInSeconds.name),
  );

  final reelL2ActivationTime = Duration(
    seconds: FirebaseRemoteConfigService().getInt(FirebaseRemoteConfigKeys.reelsL2ActivationTimeInSeconds.name),
  );

  //Show based on episodes
  final showActivationEpisodes =
      FirebaseRemoteConfigService().getInt(FirebaseRemoteConfigKeys.showActivationEpisodes.name);

  final showL1ActivationEpisodes =
      FirebaseRemoteConfigService().getInt(FirebaseRemoteConfigKeys.showL1ActivationEpisodes.name);

  final showL2ActivationEpisodes =
      FirebaseRemoteConfigService().getInt(FirebaseRemoteConfigKeys.showL2ActivationEpisodes.name);

  //App based on episodes
  final showAppActivationEpisodes =
      FirebaseRemoteConfigService().getInt(FirebaseRemoteConfigKeys.showAppActivationEpisodes.name);

  final showAppL1ActivationEpisodes =
      FirebaseRemoteConfigService().getInt(FirebaseRemoteConfigKeys.showAppL1ActivationEpisodes.name);

  final showAppL2ActivationEpisodes =
      FirebaseRemoteConfigService().getInt(FirebaseRemoteConfigKeys.showAppL2ActivationEpisodes.name);

  final wDAUinSeconds = FirebaseRemoteConfigService().getInt(FirebaseRemoteConfigKeys.wDauDurationInSeconds.name);

  final bufferingEventInterval =
      FirebaseRemoteConfigService().getInt(FirebaseRemoteConfigKeys.bufferingEventIntervalInSeconds.name);

  List<TypedUserProperty> checkReelActivation({
    required UserBloc userBloc,
    required Duration watchTime,
    required Show show,
  }) {
    final List<TypedUserProperty> properties = [];

    final activatedReels = userBloc.getListProperty(
      type: UserPropertyType.reelsActivatedShows,
      cached: true,
    );

    final l1ActivatedReels = userBloc.getListProperty(
      type: UserPropertyType.reelsL1ActivatedShows,
      cached: true,
    );

    final l2ActivatedReels = userBloc.getListProperty(
      type: UserPropertyType.reelsL2ActivatedShows,
      cached: true,
    );

    final reelsActivated = activatedReels.contains(show.id);
    final reelsL1Activated = l1ActivatedReels.contains(show.id);
    final reelsL2Activated = l2ActivatedReels.contains(show.id);

    if (!reelsActivated && watchTime >= reelActivationTime) {
      AnalyticsService.instance?.sendStringEvent(
          'reel${activatedReels.length + 1}Activated',
          getEventData(
            show: show,
          ));

      properties.add(
        TypedUserProperty(
          type: UserPropertyType.reelsActivatedShows,
          value: (activatedReels + [show.id]).join(','),
        ),
      );
    }

    if (!reelsL1Activated && watchTime >= reelL1ActivationTime) {
      AnalyticsService.instance?.sendStringEvent(
        'reel${l1ActivatedReels.length + 1}ActivatedLevel1',
        getEventData(show: show),
      );

      properties.add(
        TypedUserProperty(
          type: UserPropertyType.reelsL1ActivatedShows,
          value: (l1ActivatedReels + [show.id]).join(','),
        ),
      );
    }

    if (!reelsL2Activated && watchTime >= reelL2ActivationTime) {
      AnalyticsService.instance?.sendStringEvent(
        'reel${l2ActivatedReels.length + 1}ActivatedLevel2',
        getEventData(show: show),
      );

      properties.add(
        TypedUserProperty(
          type: UserPropertyType.reelsL2ActivatedShows,
          value: (l2ActivatedReels + [show.id]).join(','),
        ),
      );
    }

    return properties;
  }

  List<TypedUserProperty> checkShowAppActivation({
    required UserBloc userBloc,
    required Show show,
    required Reel reel,
    required int watchedReels,
  }) {
    final bool showsAppActivated = userBloc.getProperty(
          type: UserPropertyType.showsAppActivated,
          cached: true,
        ) ==
        'true';

    final bool showsAppL1Activated = userBloc.getProperty(
          type: UserPropertyType.showsAppL1Activated,
          cached: true,
        ) ==
        'true';

    final bool showsAppL2Activated = userBloc.getProperty(
          type: UserPropertyType.showsAppL2Activated,
          cached: true,
        ) ==
        'true';

    List<TypedUserProperty> propertiesToUpdate = [];
    if (!showsAppActivated && watchedReels >= showAppActivationEpisodes) {
      AnalyticsService.instance?.sendEvent(AnalyticsEvent.showsAppActivated, {});

      propertiesToUpdate.add(
        TypedUserProperty(
          type: UserPropertyType.showsAppActivated,
          value: true.toString(),
        ),
      );
    }

    if (!showsAppL1Activated && watchedReels >= showAppL1ActivationEpisodes) {
      AnalyticsService.instance?.sendEvent(AnalyticsEvent.showsAppL1Activated, {});

      propertiesToUpdate.add(TypedUserProperty(
        type: UserPropertyType.showsAppL1Activated,
        value: true.toString(),
      ));
    }

    if (!showsAppL2Activated && watchedReels >= showAppL2ActivationEpisodes) {
      AnalyticsService.instance?.sendEvent(AnalyticsEvent.showsAppL2Activated, {});

      propertiesToUpdate.add(TypedUserProperty(
        type: UserPropertyType.showsAppL2Activated,
        value: true.toString(),
      ));
    }

    return propertiesToUpdate;
  }

  List<TypedUserProperty> checkShowReelActivation({
    required Show show,
    required Reel reel,
    required UserBloc userBloc,
  }) {
    final List<TypedUserProperty> propertiesToUpdate = [];

    final activatedShows = userBloc.getListProperty(
      type: UserPropertyType.activatedShows,
      cached: true,
    );

    final l1ActivatedShows = userBloc.getListProperty(
      type: UserPropertyType.l1ActivatedShows,
      cached: true,
    );

    final l2ActivatedShows = userBloc.getListProperty(
      type: UserPropertyType.l2ActivatedShows,
      cached: true,
    );

    final showActivated = activatedShows.contains(show.id);
    final showL1Activated = l1ActivatedShows.contains(show.id);
    final showL2Activated = l2ActivatedShows.contains(show.id);

    final sp = GetIt.instance.get<SharedPreferenceService>();
    final key = "watched_episodes_" + show.id;

    final showWatchedReels = sp.get(key)?.split(",").where((e) => e.isNotEmpty).toList() ?? [];
    sp.set(key, ((showWatchedReels + [reel.id]).toSet()).join(','));

    if (!showActivated && showWatchedReels.length + 1 >= showActivationEpisodes) {
      AnalyticsService.instance?.sendStringEvent(
          'show${activatedShows.length + 1}Activated',
          getEventData(
            show: show,
          ));

      propertiesToUpdate.add(
        TypedUserProperty(
          type: UserPropertyType.activatedShows,
          value: (activatedShows + [show.id]).join(','),
        ),
      );
    }

    if (!showL1Activated && showWatchedReels.length + 1 >= showL1ActivationEpisodes) {
      AnalyticsService.instance?.sendStringEvent(
          'show${l1ActivatedShows.length + 1}ActivatedLevel1',
          getEventData(
            show: show,
          ));

      propertiesToUpdate.add(
        TypedUserProperty(
          type: UserPropertyType.l1ActivatedShows,
          value: (l1ActivatedShows + [show.id]).join(','),
        ),
      );
    }

    if (!showL2Activated && showWatchedReels.length + 1 >= showL2ActivationEpisodes) {
      AnalyticsService.instance?.sendStringEvent(
          'show${l2ActivatedShows.length + 1}ActivatedLevel2',
          getEventData(
            show: show,
          ));

      propertiesToUpdate.add(
        TypedUserProperty(
          type: UserPropertyType.l2ActivatedShows,
          value: (l2ActivatedShows + [show.id]).join(','),
        ),
      );
    }

    return propertiesToUpdate;
  }

  List<TypedUserProperty> checkReelsAppActivation({
    required UserBloc userBloc,
    required Duration watchTime,
  }) {
    List<TypedUserProperty> propertiesToUpdate = [];

    final appActivated = bool.parse(
      userBloc.getProperty(
            type: UserPropertyType.reelsAppActivated,
            cached: true,
          ) ??
          'false',
    );

    final appL1Activated = bool.parse(
      userBloc.getProperty(
            type: UserPropertyType.reelsAppL1Activated,
            cached: true,
          ) ??
          'false',
    );

    final appL2Activated = bool.parse(
      userBloc.getProperty(
            type: UserPropertyType.reelsAppL2Activated,
            cached: true,
          ) ??
          'false',
    );

    if (!appActivated && watchTime >= reelsAppActivationTime) {
      AnalyticsService.instance?.sendEvent(AnalyticsEvent.reelsAppActivated, {});

      propertiesToUpdate.add(
        TypedUserProperty(
          type: UserPropertyType.reelsAppActivated,
          value: true.toString(),
        ),
      );
    }

    if (!appL1Activated && watchTime >= reelsAppL1ActivationTime) {
      AnalyticsService.instance?.sendEvent(AnalyticsEvent.reelsAppL1Activated, {});
      propertiesToUpdate.add(
        TypedUserProperty(
          type: UserPropertyType.reelsAppL1Activated,
          value: true.toString(),
        ),
      );
    }

    if (!appL2Activated && watchTime >= reelsAppL2ActivationTime) {
      AnalyticsService.instance?.sendEvent(AnalyticsEvent.reelsAppL2Activated, {});
      propertiesToUpdate.add(
        TypedUserProperty(
          type: UserPropertyType.reelsAppL2Activated,
          value: true.toString(),
        ),
      );
    }

    return propertiesToUpdate;
  }

  void checkWDAU({required Duration duration}) {
    final sp = GetIt.instance.get<SharedPreferenceService>();
    final lastUpdated =
        DateTime.fromMillisecondsSinceEpoch(sp.getInt(SharedPreferenceKey.dailyWatchTimeLastUpdated) ?? 0);

    if (!(lastUpdated.day == DateTime.now().day &&
        lastUpdated.month == DateTime.now().month &&
        lastUpdated.year == DateTime.now().year)) {
      sp.setInt(SharedPreferenceKey.dailyWatchTime, 0);
      sp.setBool(SharedPreferenceKey.dailyWatchEventSent, false);
    }

    final dailyWatchTime = (sp.getInt(SharedPreferenceKey.dailyWatchTime) ?? 0 + duration.inMilliseconds);

    final dailyWatchTimeEventSent = sp.getBool(
      SharedPreferenceKey.dailyWatchEventSent,
      defaultValue: false,
    );

    sp.setInt(SharedPreferenceKey.dailyWatchTime, dailyWatchTime);
    sp.setInt(SharedPreferenceKey.dailyWatchTimeLastUpdated, DateTime.now().millisecondsSinceEpoch);

    if (!dailyWatchTimeEventSent && dailyWatchTime > wDAUinSeconds * 1000) {
      sp.setBool(SharedPreferenceKey.dailyWatchEventSent, true);
      AnalyticsService.instance?.sendEvent(AnalyticsEvent.reelsDailyActivated, {});
    }
  }

  (Duration appWatchTime, Map<String, int> showWatchTime, List<TypedUserProperty> properties)
      updateShowAndAppWatchTime({
    required UserBloc userBloc,
    required Duration duration,
    required Show show,
  }) {
    final Map<String, int> showWatchTime =
        (jsonDecode(userBloc.getProperty(type: UserPropertyType.showWatchTimeMS, cached: true) ?? '{}')
                as Map<String, dynamic>)
            .map(
      (key, value) => MapEntry(key, int.parse(value.toString())),
    );

    final appWatchTime = Duration(
        milliseconds: int.parse(userBloc.getProperty(type: UserPropertyType.appWatchTimeMS, cached: true) ?? '0'));

    final newAppWatchTime = appWatchTime + duration;
    final newShowWatchTime = showWatchTime;
    newShowWatchTime[show.id] = (newShowWatchTime[show.id] ?? 0) + duration.inMilliseconds;

    List<TypedUserProperty> properties = [];

    properties.add(
      TypedUserProperty(
        type: UserPropertyType.appWatchTimeMS,
        value: newAppWatchTime.inMilliseconds.toString(),
      ),
    );

    properties.add(
      TypedUserProperty(
        type: UserPropertyType.showWatchTimeMS,
        value: jsonEncode(newShowWatchTime.map((key, value) => MapEntry(key, value))),
      ),
    );

    return (appWatchTime, showWatchTime, properties);
  }

  void activationAnalytics({
    required Duration duration,
    required UserBloc userBloc,
    required Show show,
  }) {
    if (duration < const Duration(seconds: 1)) return;

    final (appWatchtime, showWatchTime, watchTimeProperties) = updateShowAndAppWatchTime(
      userBloc: userBloc,
      duration: duration,
      show: show,
    );

    checkWDAU(duration: duration);

    final reelsActivationProperties = checkReelActivation(
      userBloc: userBloc,
      watchTime: Duration(milliseconds: showWatchTime[show.id] ?? 0),
      show: show,
    );

    final appReelsActivationProperties = checkReelsAppActivation(
      userBloc: userBloc,
      watchTime: appWatchtime,
    );

    final List<TypedUserProperty> propertiesToUpdate =
        watchTimeProperties + appReelsActivationProperties + reelsActivationProperties;

    userBloc.add(
      UserPropertiesUpdateEvent(
        properties: propertiesToUpdate,
      ),
    );
  }

  void sendReelWatchTimeEvent({
    required int timeSpent,
    required bool isBackground,
    required Show show,
    required Reel reel,
  }) {
    //TODO: Enable later
    if (isBackground) return;

    final name = isBackground ? AnalyticsEvent.reelBackgroundWatchTime : AnalyticsEvent.reelForegroundWatchTime;

    AnalyticsService.instance?.sendEvent(
      name,
      getEventData(
        reel: reel,
        show: show,
        properties: {
          AnalyticsTrackingProperties.timeSpent.name: timeSpent,
        },
      ),
    );
  }

  void sendOpenEvent({
    required String source,
    required Show show,
    required Reel reel,
  }) {
    AnalyticsService.instance?.sendEvent(
      AnalyticsEvent.reelOpen,
      getEventData(
        show: show,
        reel: reel,
        source: source,
      ),
    );
  }

  void sendSeekEvent({
    required Duration from,
    required Duration to,
    required Show show,
    required Reel reel,
  }) {
    AnalyticsService.instance?.sendEvent(
      AnalyticsEvent.reelSeek,
      getEventData(
        show: show,
        reel: reel,
        properties: {
          AnalyticsTrackingProperties.from.name: from.inMilliseconds,
          AnalyticsTrackingProperties.to.name: to.inMilliseconds,
        },
      ),
    );
  }

  void sendPlaybackEvent({
    required bool playing,
    required BuildContext context,
  }) {
    final contextData = DashAnalytics.of(context)?.eventData ?? {};

    final data = {
      ...contextData,
      AnalyticsTrackingProperties.isPlaying.name: playing,
    };

    AnalyticsService.instance?.sendEvent(
      AnalyticsEvent.reelPlayback,
      data,
    );
  }

  void bufferingAnalytics({
    required VideoPlayerValue value,
    required Show show,
    required Reel reel,
  }) async {
    if (DateTime.now().difference(lastBufferingDebounce).inSeconds < 5) {
      return;
    }
    lastBufferingDebounce = DateTime.now();

    if (value.isBuffering) {
      final connectivityResult = await Connectivity().checkConnectivity();
      final maxBuffered = value.buffered.where((duration) => duration.start >= value.position).lastOrNull;

      AnalyticsService.instance?.sendEvent(
        AnalyticsEvent.videoBuffering,
        {
          AnalyticsTrackingProperties.showId.name: show.id,
          AnalyticsTrackingProperties.reelId.name: reel.reelId,
          AnalyticsTrackingProperties.networkType.name: connectivityResult.map((e) => e.name).join('.'),
          AnalyticsTrackingProperties.position.name: value.position.inSeconds,
          AnalyticsTrackingProperties.maxBufferedStart.name: maxBuffered?.startFraction(value.duration),
          AnalyticsTrackingProperties.maxBufferedEnd.name: maxBuffered?.endFraction(value.duration),
        },
      );
    }

    final buffered = value.buffered;
    if (buffered.isNotEmpty) {
      final connectivityResult = await Connectivity().checkConnectivity();

      final maxBuffered = buffered.lastWhere((duration) => duration.start >= value.position,
          orElse: () => DurationRange(
                Duration.zero,
                Duration.zero,
              ));

      if (maxBuffered.end.inSeconds > 0) {
        AnalyticsService.instance?.sendEvent(
          AnalyticsEvent.videoBuffering,
          {
            AnalyticsTrackingProperties.showId.name: show.id,
            AnalyticsTrackingProperties.reelId.name: reel.id,
            AnalyticsTrackingProperties.networkType.name: connectivityResult.map((e) => e.name).join('.'),
            AnalyticsTrackingProperties.position.name: value.position.inSeconds,
            AnalyticsTrackingProperties.maxBufferedStart.name: maxBuffered.startFraction(value.duration),
            AnalyticsTrackingProperties.maxBufferedEnd.name: maxBuffered.endFraction(value.duration),
          },
        );
      }
    }
  }

  void watchTimeAnalytics({
    required VideoPlayerValue value,
    required bool isPlaying,
    required bool isAppInBackground,
  }) {
    if (value.isPlaying && !totalStopwatch.isRunning) {
      totalStopwatch.start();
    } else if (!value.isPlaying && totalStopwatch.isRunning) {
      totalStopwatch.stop();
    }

    if (isAppInBackground) {
      if (value.isPlaying && !backgroundStopwatch.isRunning) {
        backgroundStopwatch.start();
      } else if (!value.isPlaying && backgroundStopwatch.isRunning) {
        backgroundStopwatch.stop();
      }
    } else {
      if (value.isPlaying && !foregroundStopwatch.isRunning) {
        foregroundStopwatch.start();
      } else if (!value.isPlaying && foregroundStopwatch.isRunning) {
        foregroundStopwatch.stop();
      }
    }
  }

  void onFinish({
    required UserBloc userBloc,
    required Show show,
    required Reel reel,
  }) {
    if (finishEventSent) return;
    finishEventSent = true;

    AnalyticsService.instance?.sendEvent(
      AnalyticsEvent.reelFinish,
      getEventData(
        reel: reel,
        show: show,
      ),
    );

    final sp = GetIt.instance.get<SharedPreferenceService>();
    final watchedReels = sp.getList(SharedPreferenceKey.watchedEpisodes, defaultValue: []) ?? [];
    if (watchedReels.contains(reel.id)) return;
    sp.setList(SharedPreferenceKey.watchedEpisodes, watchedReels + [reel.id]);

    final showActivationProperties = checkShowReelActivation(
      show: show,
      reel: reel,
      userBloc: userBloc,
    );

    final showAppActivationProperties = checkShowAppActivation(
      userBloc: userBloc,
      show: show,
      reel: reel,
      watchedReels: watchedReels.length + 1,
    );

    userBloc.add(
      UserPropertiesUpdateEvent(
        properties: showActivationProperties + showAppActivationProperties,
      ),
    );
  }

  void playbackAnalytics({
    required VideoPlayerValue value,
    required bool isPlaying,
    required bool isAppInBackground,
    required UserBloc userBloc,
    required Show show,
    required Reel reel,
  }) {
    if (DateTime.now().difference(lastPlaybackDebounce).inSeconds < 1) {
      return;
    }
    lastPlaybackDebounce = DateTime.now();

    watchTimeAnalytics(value: value, isPlaying: isPlaying, isAppInBackground: isAppInBackground);

    double progress = value.position.inMilliseconds / value.duration.inMilliseconds;
    if (progress > reelFinishProgress) {
      onFinish(
        userBloc: userBloc,
        show: show,
        reel: reel,
      );
    }
  }

  void onInit({required Duration duration, required DateTime screenOpenTime}) async {
    AnalyticsService.instance?.sendEvent(
      AnalyticsEvent.videoInitialized,
      getEventData(show: show, reel: reel, properties: {
        AnalyticsTrackingProperties.networkType.name:
            (await Connectivity().checkConnectivity()).map((e) => e.name).join('.'),
        AnalyticsTrackingProperties.duration.name: duration.inMilliseconds,
        AnalyticsTrackingProperties.source.name: Position.reelScreen.name,
        AnalyticsTrackingProperties.screenLoadTime.name: DateTime.now().difference(screenOpenTime).inMilliseconds,
      }),
    );
  }
}
