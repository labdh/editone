import 'dart:ui';

import 'package:analytics/bloc/impression_bloc/impression_bloc.dart';
import 'package:analytics/enums/analytics_enum.dart';
import 'package:analytics/services/analytics_service.dart';
import 'package:authentication/authentication.dart';
import 'package:component_library/component_library.dart';
import 'package:dash_video_player/media_player_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:reels/bloc/ads_cubit/ads_cubit.dart';
import 'package:reels/bloc/app/app_bloc.dart';
import 'package:reels/bloc/deeplink_bloc/deeplink_cubit.dart';
import 'package:reels/bloc/iap_bloc/iap_bloc.dart';
import 'package:reels/bloc/subscription_bloc/subscription_cubit.dart';
import 'package:reels/bloc/user_bloc/user_bloc.dart';
import 'package:reels/bloc/user_reaction_bloc/user_reaction_bloc.dart';
import 'package:reels/bloc/wallet_bloc/wallet_bloc.dart';
import 'package:reels/routing/router.dart';
import 'package:reels/ui/screens/global_listeners.dart';
import 'package:reels/ui/screens/home/bloc/home_bloc.dart';
import 'package:reels/ui/screens/my-shows/bloc/user_history_bloc.dart';
import 'package:reels/ui/screens/reel/bloc/next-show/next_show_bloc.dart';
import 'package:reels/ui/screens/reel/bloc/reels/reels_bloc.dart';
import 'package:reels/ui/screens/reel/bloc/show/show_bloc.dart';

class App extends StatelessWidget {
  const App({
    required this.authenticationRepository,
    required this.mediaService,
    super.key,
  });

  final AuthenticationRepository authenticationRepository;
  final DashMediaPlayerService mediaService;

  @override
  Widget build(BuildContext context) {
    SystemChrome.setPreferredOrientations(
      [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown],
    );

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthenticationRepository>(
          create: (_) => authenticationRepository,
        ),
        RepositoryProvider<DashMediaPlayerService>(
          create: (_) => mediaService,
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AdsCubit>(create: (context) => AdsCubit()),
          BlocProvider<ImpressionBloc>(create: (context) => ImpressionBloc(ImpressionReadyState())),
          BlocProvider<IAPBloc>(create: (context) => IAPBloc()),
          BlocProvider<WalletBloc>(create: (context) => WalletBloc()),
          BlocProvider<UserBloc>(create: (context) => UserBloc()),
          BlocProvider<DeeplinkCubit>(create: (context) => DeeplinkCubit()),
          BlocProvider(create: (_) => SubscriptionCubit()..init()),
          BlocProvider(create: (_) => AppBloc(const AppInitialState())),
          BlocProvider(
            create: (_) => AuthBloc(authenticationRepository: authenticationRepository),
          ),
          BlocProvider(
            create: (_) => LoginCubit(authenticationRepository),
          ),
          BlocProvider<HomeBloc>(
            create: (context) => HomeBloc()..add(HomeLoadEvent()),
          ),
          BlocProvider<UserReactionBloc>(
            create: (context) => UserReactionBloc()..add(UserReactionLoad()),
          ),
          BlocProvider<UserHistoryBloc>(
            create: (context) => UserHistoryBloc()..add(UserHistoryLoad()),
          ),
          BlocProvider<ShowBloc>(create: (_) => ShowBloc()),
          BlocProvider<ReelsBloc>(create: (_) => ReelsBloc()),
          BlocProvider<NextShowBloc>(create: (_) => NextShowBloc()),
        ],
        child: const AppView(),
      ),
    );
  }
}

class AppView extends StatefulWidget {
  const AppView({super.key});

  @override
  AppViewState createState() => AppViewState();
}

class AppViewState extends State<AppView> {
  late final AppLifecycleListener _listener;

  @override
  void initState() {
    super.initState();
    //FlutterNativeSplash.remove();

    //if (BlocProvider.of<DeepLinkBloc>(context).state is Initial &&
    //    BlocProvider.of<AppBloc>(context).state.isFirstLaunch) {
    //  BlocProvider.of<DeepLinkBloc>(context).add(InitDeepLinking());
    //}

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    _listener = AppLifecycleListener(
      // See https://api.flutter.dev/flutter/dart-ui/AppLifecycleState.html
      // https://api.flutter.dev/flutter/widgets/AppLifecycleListener-class.html

      // Called when views are detached but flutter engine is still on;
      // The application defaults to this state before it initializes,
      onDetach: () {
        AnalyticsService.instance?.logDeveloperEvent(eventName: DevAnalyticEvents.appDetach, parameters: {});
      },

      //Loosing input focus (System dialogs, phone calls)
      onInactive: () {
        AnalyticsService.instance?.logDeveloperEvent(eventName: DevAnalyticEvents.appInactive, parameters: {});
      },

      // Called when the app is in the background, replaced by another app
      onPause: () {
        AnalyticsService.instance?.logDeveloperEvent(eventName: DevAnalyticEvents.appPause, parameters: {});
        AnalyticsService.instance?.flush();
      },

      //running, has input focus and is visible.
      onResume: () {
        AnalyticsService.instance?.logDeveloperEvent(eventName: DevAnalyticEvents.appResume, parameters: {});
      },

      //resumed after pause
      onRestart: () {
        AnalyticsService.instance?.logDeveloperEvent(eventName: DevAnalyticEvents.appRestart, parameters: {});
      },

      // Only called when the app termination in cancellable.
      onExitRequested: () async {
        // AnalyticsService.instance?.flush();
        return AppExitResponse.exit;
      },

      //just before the application is replaced by another application
      onHide: () {
        AnalyticsService.instance?.logDeveloperEvent(eventName: DevAnalyticEvents.appHide, parameters: {});
        AnalyticsService.instance?.sendAppCloseEvent();
        // UserJourneyService.instance.stopRecording();
        // // Flush all the impressions
        context.read<ImpressionBloc>().add(const ImpressionFlushEvent());
      },

      //application replaces another application in the foreground
      onShow: () {
        AnalyticsService.instance?.logDeveloperEvent(eventName: DevAnalyticEvents.appShow, parameters: {});
        // UserJourneyService.instance.startRecording();
      },
    );
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: ScaffoldMessenger(
        key: scaffoldMessengerKey,
        child: Scaffold(
          body: GlobalListeners(
            child: CupertinoApp.router(
              title: 'Dashtoon',
              theme: CupertinoThemeData(
                brightness: Brightness.dark,
                textTheme: CupertinoTextThemeData(
                  tabLabelTextStyle: AppText.tags2,
                ),
                primaryColor: AppColor.primary,
              ),
              localizationsDelegates: const [
                DefaultMaterialLocalizations.delegate,
              ],
              routerConfig: router,
            ),
          ),
        ),
      ),
    );
  }
}
