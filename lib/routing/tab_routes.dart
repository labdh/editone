import 'package:flutter/cupertino.dart';
import 'package:reels/routing/routes.dart';

abstract class TabRoute implements AppRoute {
  GlobalKey<NavigatorState> get navigatorKey;
}

class HomeRoute implements TabRoute {
  @override
  String get name => 'Home';

  @override
  GlobalKey<NavigatorState> get navigatorKey => GlobalKey<NavigatorState>(debugLabel: name);

  @override
  String get path => '/home';
}

class ExploreRoute implements TabRoute {
  @override
  String get name => 'Explore';

  @override
  GlobalKey<NavigatorState> get navigatorKey => GlobalKey<NavigatorState>(debugLabel: name);

  @override
  String get path => '/explore';
}

class ProfileRoute implements TabRoute {
  @override
  String get name => 'Profile';

  @override
  GlobalKey<NavigatorState> get navigatorKey => GlobalKey<NavigatorState>(debugLabel: name);

  @override
  String get path => '/profile';
}

class MyShowsRoute implements TabRoute {
  @override
  String get name => 'MyShows';

  @override
  GlobalKey<NavigatorState> get navigatorKey => GlobalKey<NavigatorState>(debugLabel: name);

  @override
  String get path => '/my-list';
}
