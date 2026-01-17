import 'package:analytics/analytics.dart';
import 'package:analytics/services/analytics_service.dart';
import 'package:component_library/component_library.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';

class CupertinoScaffoldWithNavBar extends StatefulWidget {
  const CupertinoScaffoldWithNavBar({
    required this.navigationShell,
    required this.children,
    Key? key,
  }) : super(key: key ?? const ValueKey<String>('ScaffoldWithNavBar'));

  /// The navigation shell and container for the branch Navigators.
  final StatefulNavigationShell navigationShell;

  /// The children (branch Navigators) to display in a custom container
  final List<Widget> children;

  @override
  State<CupertinoScaffoldWithNavBar> createState() => _CupertinoScaffoldWithNavBarState();
}

class _CupertinoScaffoldWithNavBarState extends State<CupertinoScaffoldWithNavBar> {
  late final CupertinoTabController tabController =
      CupertinoTabController(initialIndex: widget.navigationShell.currentIndex);

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  final items = [
    BottomNavigationBarItem(
      icon: SvgPicture.asset('assets/svg/bottom-nav/home.svg', height: 22),
      activeIcon: SvgPicture.asset('assets/svg/bottom-nav/home-filled.svg', height: 22),
      label: 'Discover',
    ),
    BottomNavigationBarItem(
      icon: SvgPicture.asset('assets/svg/bottom-nav/explore.svg', height: 22),
      activeIcon: SvgPicture.asset('assets/svg/bottom-nav/explore-filled.svg', height: 22),
      label: 'For You',
    ),
    BottomNavigationBarItem(
      icon: SvgPicture.asset('assets/svg/bottom-nav/bookmark.svg', height: 22),
      activeIcon: SvgPicture.asset('assets/svg/bottom-nav/bookmark-filled.svg', height: 22),
      label: 'My Shows',
    ),
    BottomNavigationBarItem(
      icon: SvgPicture.asset('assets/svg/bottom-nav/profile.svg', height: 22),
      activeIcon: SvgPicture.asset('assets/svg/bottom-nav/profile-filled.svg', height: 22),
      label: 'Profile',
    ),
  ];

  void _onTap(int index) {
    AnalyticsService.instance?.sendEvent(AnalyticsEvent.navigateTab, {
      AnalyticsTrackingProperties.idx.name: index,
      AnalyticsTrackingProperties.name.name: items[index].label,
    });
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoTabScaffold(
      backgroundColor: AppColor.baseBlack,
      controller: tabController,
      key: ValueKey(widget.navigationShell.currentIndex),
      tabBar: CupertinoTabBar(
        iconSize: 24,
        backgroundColor: AppColor.baseBlack,
        height: 64,
        items: items,
        currentIndex: widget.navigationShell.currentIndex,
        onTap: _onTap,
      ),
      tabBuilder: (BuildContext context, int index) => widget.children[index],
    );
  }
}
