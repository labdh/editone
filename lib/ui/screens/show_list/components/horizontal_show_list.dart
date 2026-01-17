import 'package:analytics/enums/analytics_entity_type.dart';
import 'package:component_library/component_library.dart';
import 'package:core/models/base_enum.dart';
import 'package:core/models/show.dart';
import 'package:flutter/material.dart';
import 'package:reels/ui/screens/show_list/components/horizontal_show_list_item.dart';

class HorizontalShowList extends StatefulWidget {
  final List<Show> shows;
  final BaseEnum source;
  final bool replaceRoutes;
  final bool isBlockbusterModule;
  final Map<String, dynamic>? properties;
  final String? parentId;
  final AnalyticsEntityType? parentEntityType;

  const HorizontalShowList({
    super.key,
    required this.shows,
    required this.source,
    required this.replaceRoutes,
    this.isBlockbusterModule = false,
    this.properties,
    this.parentId,
    this.parentEntityType,
  });

  @override
  State<HorizontalShowList> createState() => _HorizontalShowListState();
}

class _HorizontalShowListState extends State<HorizontalShowList> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal:AppSpacing.m, vertical: AppSpacing.s),
      child: ListView.builder(
        shrinkWrap: true,
        physics: const ScrollPhysics(),
        itemCount: widget.shows.length,
        itemBuilder: (context, index) {
          return HorizontalShowListItem(
            replaceRoutes: widget.replaceRoutes,
            show: widget.shows[index],
            yPos: index,
            source: widget.source,
            isBlockbusterShow: widget.isBlockbusterModule,
            parentId: widget.parentId,
            parentEntityType: widget.parentEntityType,
            properties: widget.properties,
          );
        },
      ),
    );
  }
}
