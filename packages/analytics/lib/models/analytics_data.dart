import 'package:analytics/enums/analytics_entity_type.dart';
import 'package:analytics/enums/analytics_enum.dart';
import 'package:analytics/models/impression.dart';
import 'package:analytics/utils/event_utils.dart';
import 'package:core/models/base_enum.dart';
import 'package:core/models/entity.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

import '../services/session_service.dart';

class AnalyticsData {
  final String id;
  final EntityType entityType;
  final BaseEnum source;
  final String? parentId;
  final AnalyticsEntityType? parentEntityType;
  final int? xPos;
  final int? yPos;
  final String? screenName;
  final Map<String, dynamic>? properties;

  AnalyticsData({
    this.entityType = EntityType.show,
    required this.id,
    this.parentId,
    this.parentEntityType,
    required this.source,
    this.screenName,
    this.xPos,
    this.yPos,
    this.properties,
  });

  Map<String, dynamic> get eventData {
    final data = getEventData(
      source: source.name,
      xPos: xPos,
      yPos: yPos,
      properties: properties,
    );

    switch (entityType) {
      case EntityType.show:
        data[AnalyticsTrackingProperties.showId.name] = id;
        break;
      case EntityType.reel:
        data[AnalyticsTrackingProperties.reelId.name] = id;
        break;
      case EntityType.dashcash:
        break;
      case EntityType.product:
        break;
      default:
        break;
    }

    if (parentId != null) {
      if (parentEntityType == AnalyticsEntityType.show) {
        data[AnalyticsTrackingProperties.sourceShowId.name] = parentId;
      } else if (parentEntityType == AnalyticsEntityType.reel) {
        data[AnalyticsTrackingProperties.reelId.name] = parentId;
      }
    }
    return data;
  }

  ImpressionDTO get impressionData => ImpressionDTO(
        entityId: id,
        entityType: entityType.name,
        positionId: source.name,
        xPos: xPos,
        yPos: yPos,
        parentEntityId: parentId,
        parentEntityType: parentEntityType?.name,
        userId: FirebaseAuth.instance.currentUser?.uid ?? '',
        screenName: screenName ?? '',
        actionType: ImpressionActionType.view,
        sessionId: SessionService().sessionId,
      );
}

class DashAnalytics extends InheritedWidget {
  final AnalyticsData data;

  const DashAnalytics({
    super.key,
    required this.data,
    required super.child,
  });

  static DashAnalytics? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<DashAnalytics>();
  }

  @override
  bool updateShouldNotify(covariant DashAnalytics oldWidget) {
    //TODO: implement updateShouldNotify
    return false;
  }

  Map<String, dynamic> get eventData => data.eventData;

  ImpressionDTO get impressionData => data.impressionData;
}
