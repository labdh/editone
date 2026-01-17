import 'package:component_library/component_library.dart';
import 'package:core/models/entity.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:reels/ui/screens/home/components/layout_element.dart';

import '../bloc/home_bloc.dart';

class RenderLayout extends StatefulWidget {
  final ValueNotifier<bool> topBarVisibilityNotifier;

  const RenderLayout({super.key, required this.topBarVisibilityNotifier});

  @override
  State<RenderLayout> createState() => _RenderLayoutState();
}

class _RenderLayoutState extends State<RenderLayout> {
  final ScrollController _scrollController = ScrollController();
  final lastScrollTimeStamp = DateTime.now().millisecondsSinceEpoch;

  void debounce(Function action) {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now - lastScrollTimeStamp > 100) {
      action();
    }
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      debounce(() {
        if (_scrollController.position.userScrollDirection == ScrollDirection.reverse) {
          widget.topBarVisibilityNotifier.value = false;
        } else {
          widget.topBarVisibilityNotifier.value = true;
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeBlocState>(
      builder: (BuildContext context, HomeBlocState state) {
        if (state is! HomeBlocLoaded) {
          return Center(
            child: CupertinoActivityIndicator(),
          );
        }

        final layout = state.layout;
        final bannerContentMap = {for (var e in layout.bannerContent) e.data.id: e};
        final showMap = {for (var e in layout.shows) e.id: e};

        return SafeArea(
          top: false,
          child: RefreshIndicator(
            onRefresh: () async {
              context.read<HomeBloc>().add(HomeLoadEvent());
            },
            child: ListView.builder(
              controller: _scrollController,
              padding: EdgeInsets.only(
                bottom: AppSpacing.l,
              ),
              itemBuilder: (context, index) {
                final subsection = state.layout.layoutSubSections[index];

                var data = <dynamic>[];
                if (subsection.entityType == EntityType.bannerContent) {
                  data = subsection.entityIds.map((e) => bannerContentMap[e]).toList();
                } else if (subsection.entityType == EntityType.show) {
                  data = subsection.entityIds.map((e) => showMap[e]).toList();
                }

                if (data.isEmpty) {
                  if (!(subsection.entityType == EntityType.subscriptionCard)) {
                    return Container();
                  }
                }

                return LayoutElement(
                  data: data,
                  layoutSubSection: subsection,
                );
              },
              itemCount: layout.layoutSubSections.length,
            ),
          ),
        );
      },
    );
  }
}
