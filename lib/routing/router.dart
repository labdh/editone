import 'package:analytics/analytics.dart';
import 'package:analytics/services/analytics_service.dart';
import 'package:dash_video_player/bloc/preload_bloc/preload_cubit.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:reels/config/constants/router_query_params.dart';
import 'package:reels/models/enums/positions.dart';
import 'package:reels/routing/tab_routes.dart';
import 'package:reels/ui/base/scaffold_with_nested_navigation.dart';
import 'package:reels/ui/screens/home/home_screen.dart';
import 'package:reels/ui/screens/my-shows/my_shows_screen.dart';
import 'package:reels/ui/screens/profile/delete_account_screen.dart';
import 'package:reels/ui/screens/profile/profile_screen.dart';
import 'package:reels/ui/screens/reel/bloc/show/show_bloc.dart';
import 'package:reels/ui/screens/reel/reel_screen.dart';
import 'package:reels/ui/screens/settings/settings_screen.dart';
import 'package:reels/ui/screens/show_list/show_list_screen.dart';
import 'package:reels/ui/screens/wallet/transaction_history.dart';
import 'package:reels/ui/screens/wallet/wallet_screen.dart';

import '../ui/screens/explore/explore_screen.dart';
import '../ui/screens/reel/bloc/reels/reels_bloc.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

final homeRoute = HomeRoute();
final exploreRoute = ExploreRoute();
final profileRoute = ProfileRoute();
final myShowsRoute = MyShowsRoute();

GoRouter router = GoRouter(
  onException: (BuildContext context, GoRouterState state, GoRouter router) {
    AnalyticsService.instance?.sendEvent(
      AnalyticsEvent.routingError,
      {
        AnalyticsTrackingProperties.error.name: state.error?.message,
        AnalyticsTrackingProperties.path.name: state.uri.path,
        AnalyticsTrackingProperties.queryParams.name: state.uri.queryParameters,
        AnalyticsTrackingProperties.pathParams.name: state.pathParameters,
      },
    );
  },
  initialLocation: homeRoute.path,
  navigatorKey: rootNavigatorKey,
  routes: [
    StatefulShellRoute(
      builder: (
        BuildContext context,
        GoRouterState state,
        StatefulNavigationShell navigationShell,
      ) {
        return navigationShell;
      },
      navigatorContainerBuilder: (
        BuildContext context,
        StatefulNavigationShell navigationShell,
        List<Widget> children,
      ) {
        return CupertinoScaffoldWithNavBar(
          navigationShell: navigationShell,
          children: children,
        );
      },
      branches: [
        homeTab(),
        exploreTab(),
        myShowsTab(),
        profileTab(),
      ],
    ),
    GoRoute(
      name: 'reel',
      path: '/reel/:id',
      pageBuilder: (context, state) {
        final id = state.pathParameters['id'] ?? '';
        final openEpisodeList = state.uri.queryParameters['openList'] == 'true';
        final videoStartPercentage =
            double.tryParse(state.uri.queryParameters[RouteQueryParams.videoStartPercentage.name] ?? 0.0.toString()) ??
                0.0;
        final nextReelId = state.uri.queryParameters[RouteQueryParams.nextReelId.name];

        ShowBloc _showBloc = context.read<ShowBloc>();
        ReelsBloc _reelsBloc = context.read<ReelsBloc>();

        if (_showBloc.state is ShowLoadedState) {
          if (_showBloc.state.showId != id) {
            _showBloc.add(ShowLoadEvent(
              id: id,
              emitLoading: true,
            ));
          }
        } else {
          if (_showBloc.state is! ShowLoadingState) {
            _showBloc.add(ShowLoadEvent(
              id: id,
              emitLoading: true,
            ));
          }
        }

        if (_reelsBloc.state is ReelsLoadedState) {
          if (_reelsBloc.state.showId != id) {
            _reelsBloc.add(ReelsLoadEvent(
              showId: id,
              emitLoading: true,
            ));
          }
        } else {
          if (_reelsBloc.state is! ReelsLoadingState) {
            _reelsBloc.add(ReelsLoadEvent(
              showId: id,
              emitLoading: true,
            ));
          }
        }

        List<String> handleVideoLoad(int index) {
          final reelsState = context.read<ReelsBloc>().state;
          if (reelsState is ReelsLoadedState) {
            return reelsState.reels.map((reel) => reel.videoUrl).toList();
          }
          return List.empty();
        }

        return CupertinoPage(
          child: BlocProvider<PreloadCubit>(
            create: (context) => PreloadCubit(PreloadState(fetchCallback: handleVideoLoad)),
            child: ReelScreen(
              id: id,
              openEpisodeList: openEpisodeList,
              source: state.uri.queryParameters['source'] ?? 'unknown',
              data: state.uri.queryParameters,
              videoStartPercentage: videoStartPercentage,
              initialReelId: nextReelId,
            ),
          ),
        );
      },
    ),
    GoRoute(
      name: 'next-reel',
      path: '/next-reel/:id',
      pageBuilder: (context, state) {
        final id = state.pathParameters['id'] ?? '';
        final openEpisodeList = state.uri.queryParameters['openList'] == 'true';
        final videoStartPercentage =
            double.tryParse(state.uri.queryParameters[RouteQueryParams.videoStartPercentage.name] ?? 0.0.toString()) ??
                0.0;

        ShowBloc _showBloc = context.read<ShowBloc>();
        ReelsBloc _reelsBloc = context.read<ReelsBloc>();

        if (_showBloc.state is ShowLoadedState) {
          if (_showBloc.state.showId != id) {
            _showBloc.add(ShowLoadEvent(
              id: id,
              emitLoading: true,
            ));
          }
        } else {
          if (_showBloc.state is! ShowLoadingState) {
            _showBloc.add(ShowLoadEvent(
              id: id,
              emitLoading: true,
            ));
          }
        }

        if (_reelsBloc.state is ReelsLoadedState) {
          if (_reelsBloc.state.showId != id) {
            _reelsBloc.add(ReelsLoadEvent(showId: id, emitLoading: true));
          }
        } else {
          if (_reelsBloc.state is! ReelsLoadingState) {
            _reelsBloc.add(ReelsLoadEvent(showId: id, emitLoading: true));
          }
        }

        List<String> handleVideoLoad(int index) {
          final reelsState = context.read<ReelsBloc>().state;
          if (reelsState is ReelsLoadedState) {
            return reelsState.reels.map((reel) => reel.videoUrl).toList();
          }
          return List.empty();
        }

        return CustomTransitionPage(
          key: ValueKey(state.pageKey.value + '-${id}'),
          child: BlocProvider(
            create: (context) => PreloadCubit(PreloadState(fetchCallback: handleVideoLoad)),
            child: ReelScreen(
              id: id,
              openEpisodeList: openEpisodeList,
              source: state.uri.queryParameters['source'] ?? 'unknown',
              videoStartPercentage: videoStartPercentage,
            ),
          ),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 1), // Start from bottom
                end: Offset.zero, // End at normal position
              ).animate(animation),
              child: child,
            );
          },
        );
      },
    ),
    GoRoute(
      name: 'show-list',
      path: '/show-list',
      pageBuilder: (context, state) {
        final data = state.extra as dynamic;
        final classifiers = data['classifiers'] as String;
        final title = data['title'] as String;
        final Position source = Position.valueOf(data['source'] as String);
        return CupertinoPage(
          child: ShowListScreen(
            classifiers: classifiers,
            title: title,
            source: source,
          ),
        );
      },
    ),
    GoRoute(
      name: 'profile',
      path: '/profile',
      pageBuilder: (context, state) {
        return CupertinoPage(
          child: ProfileScreen(),
        );
      },
    ),
    GoRoute(
      name: 'settings',
      path: '/settings',
      routes: [
        GoRoute(
          path: '/delete-account',
          name: 'delete-account',
          pageBuilder: (context, state) {
            return CupertinoPage(
              child: DeleteAccountScreen(),
            );
          },
        ),
      ],
      pageBuilder: (context, state) {
        return CupertinoPage(
          child: SettingsScreen(),
        );
      },
    ),
    GoRoute(
        name: 'wallet',
        path: '/wallet',
        pageBuilder: (context, state) {
          return CupertinoPage(
            child: WalletScreen(),
          );
        },
        routes: [
          GoRoute(
              path: '/history',
              name: 'history',
              pageBuilder: (context, state) {
                return CupertinoPage(
                  child: TransactionHistory(),
                );
              })
        ])
  ],
);

StatefulShellBranch homeTab() => StatefulShellBranch(
      preload: true,
      navigatorKey: homeRoute.navigatorKey,
      routes: [
        GoRoute(
          path: homeRoute.path,
          pageBuilder: (context, state) => NoTransitionPage(
            child: HomeScreen(),
          ),
        ),
      ],
    );

StatefulShellBranch exploreTab() => StatefulShellBranch(
      preload: true,
      navigatorKey: exploreRoute.navigatorKey,
      routes: [
        GoRoute(
          path: exploreRoute.path,
          pageBuilder: (context, state) => NoTransitionPage(
            child: ExploreScreen(),
          ),
        ),
      ],
    );

StatefulShellBranch profileTab() => StatefulShellBranch(
      preload: true,
      navigatorKey: profileRoute.navigatorKey,
      routes: [
        GoRoute(
          path: profileRoute.path,
          pageBuilder: (context, state) => CupertinoPage(child: ProfileScreen()),
        ),
      ],
    );

StatefulShellBranch myShowsTab() => StatefulShellBranch(
      preload: true,
      navigatorKey: myShowsRoute.navigatorKey,
      routes: [
        GoRoute(
          path: myShowsRoute.path,
          pageBuilder: (context, state) => CupertinoPage(child: MyShowsScreen()),
        ),
      ],
    );
