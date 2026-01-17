import 'dart:async';
import 'dart:developer';

import 'package:analytics/analytics.dart';
import 'package:analytics/services/analytics_service.dart';
import 'package:analytics/services/performance_tracer.dart';
import 'package:analytics/services/session_service.dart';
import 'package:audio_service/audio_service.dart';
import 'package:authentication/authentication.dart';
import 'package:core/constants/app_constants.dart';
import 'package:core/constants/app_flavour.dart';
import 'package:core/constants/app_variable.dart';
import 'package:core/network/http_client.dart';
import 'package:core/services/firebase_remote_config.dart';
import 'package:core/services/shared_preference_service.dart';
import 'package:dash_video_player/media_player_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_flavor/flutter_flavor.dart';
import 'package:get_it/get_it.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:reels/config/firebase/firebase_options_development.dart';
import 'package:reels/config/firebase/firebase_options_stable.dart';
import 'package:reels/services/firebase_service.dart';

import 'app_bloc_observer.dart';

Future<void> flutterSetup() async {
  FlutterError.onError = (details) {
    log(details.exceptionAsString(), stackTrace: details.stack);
  };

  WidgetsFlutterBinding.ensureInitialized();

  Bloc.observer = const AppBlocObserver();
  HydratedBloc.storage = await HydratedStorage.build(
    storageDirectory: HydratedStorageDirectory(
      (await getApplicationDocumentsDirectory()).path,
    ),
  );
  unawaited(SystemChrome.setPreferredOrientations(
    [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown],
  ));
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
}

bool checkForFirstTimeLaunch() {
  final sp = GetIt.instance.get<SharedPreferenceService>();
  final res = sp.getBool(SharedPreferenceKey.firstTimeLaunch, defaultValue: true);
  sp.setBool(SharedPreferenceKey.firstTimeLaunch, false);
  return res;
}

Future<void> initFirebase() async {
  PerformanceTracer().log(PerformanceEventType.firebaseInitDuration);

  final firebaseService = FirebaseService();
  await firebaseService.init(
    FlavorConfig.instance.variables[AppConstants.flavor.name] == AppFlavour.production.name
        ? FirebaseOptionsStable.currentPlatform
        : FirebaseOptionsDevelopment.currentPlatform,
  );
  PerformanceTracer().log(PerformanceEventType.firebaseInitDuration);
}

Future<AuthenticationRepository> authRepositorySetup({
  required bool isFirstTimeLaunch,
}) async {
  PerformanceTracer().log(PerformanceEventType.authInitDuration);

  final authenticationRepository = AuthenticationRepository();
  if (authenticationRepository.currentUser == null) {
    await authenticationRepository.logInAnonymously();
  } else if (isFirstTimeLaunch) {
    await authenticationRepository.logOut();
    await authenticationRepository.logInAnonymously();
  }

  PerformanceTracer().log(PerformanceEventType.authInitDuration);
  return authenticationRepository;
}

Future<DashMediaPlayerService> initMediaService() async {
  PerformanceTracer().log(PerformanceEventType.audioServiceDuration);

  final service = await AudioService.init(
    builder: DashMediaPlayerService.new,
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'DashReels',
      androidNotificationChannelName: 'DashReels',
    ),
  );
  PerformanceTracer().log(PerformanceEventType.audioServiceDuration);
  return service;
}

HttpClient initHttpClient(AuthenticationRepository auth, AnalyticsService analytics) {
  return HttpClient(
    http2Enabled: !kDebugMode,
    baseUrl: FlavorConfig.instance.variables[AppVariable.baseUrl.name]! as String,
    token: auth.currentUser!.getIdToken,
    sessionId: () => SessionService().sessionId,
    eventLogger: ({required Map<String, dynamic> data, required bool isError}) {
      if (isError) {
        analytics.logDeveloperEvent(
          eventName: DevAnalyticEvents.apiCallError,
          parameters: data,
        );
        analytics.sendEvent(
          AnalyticsEvent.apiCallError,
          data,
        );
      } else {
        analytics.logDeveloperEvent(
          eventName: DevAnalyticEvents.apiCall,
          parameters: data,
        );
      }
    },
  );
}

Future<(AuthenticationRepository, DashMediaPlayerService)> setupMain() async {
  PerformanceTracer().log(PerformanceEventType.mainBlockDuration);

  await flutterSetup();

  final getIt = GetIt.instance;
  SharedPreferenceService sharedPreferenceService = await SharedPreferenceService.init();
  getIt.registerSingleton<SharedPreferenceService>(sharedPreferenceService);
  final isFirstTimeLaunch = checkForFirstTimeLaunch();

  final mediaServiceFuture = initMediaService();

  // init firebase
  final firebaseSetupFuture = initFirebase();
  await Future.wait([firebaseSetupFuture]);

  final authenticationRepository = await authRepositorySetup(
    isFirstTimeLaunch: isFirstTimeLaunch,
  );

  final analyticsService = AnalyticsService();
  final httpClient = initHttpClient(authenticationRepository, AnalyticsService.instance!);

  SessionService().init(
    timeout: FirebaseRemoteConfigService().getInt(FirebaseRemoteConfigKeys.sessionTimeout.name),
  );

  await Future.wait([analyticsService.init(), httpClient.init()]);
  getIt.registerSingleton<HttpClient>(httpClient);

  PerformanceTracer().log(PerformanceEventType.mainBlockDuration);
  return (authenticationRepository, await mediaServiceFuture);
}

Future<void> bootstrap(
  FutureOr<Widget> Function(
    AuthenticationRepository authenticationRepository,
    DashMediaPlayerService mediaService,
  ) builder,
) async {
  PerformanceTracer().log(PerformanceEventType.init);

  final (authenticationRepository, mediaService) = await setupMain();
  AnalyticsService.instance?.sendAppOpenEvent(
    source: AppOpenSource.main,
  );

  PerformanceTracer().log(PerformanceEventType.init);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: [
    SystemUiOverlay.bottom,
    SystemUiOverlay.top,
  ]);
  runApp(await builder(authenticationRepository, mediaService));
}
