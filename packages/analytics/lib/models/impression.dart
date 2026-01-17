import 'package:equatable/equatable.dart';

class Impression extends Equatable {
  final DateTime timestamp;
  final String userId;
  final String entityType;
  final String entityId;
  final String screenName;
  final ImpressionActionType actionType;
  final String positionId;
  final int? xPos;
  final int? yPos;
  final String? parentEntityId;
  final String? parentEntityType;
  final String sessionId;

  const Impression({
    required this.timestamp,
    required this.userId,
    required this.entityType,
    required this.entityId,
    required this.screenName,
    required this.actionType,
    required this.positionId,
    this.xPos,
    this.yPos,
    this.parentEntityId,
    this.parentEntityType,
    required this.sessionId,
  });

  Map<String, dynamic> toJson() {
    return {
      'createdAt': timestamp.millisecondsSinceEpoch,
      'userId': userId,
      'entityType': entityType.toString(),
      'entityId': entityId,
      'screenId': screenName,
      'impressionType': actionType.name,
      'positionId': positionId,
      'xPos': xPos,
      'yPos': yPos,
      'parentEntityId': parentEntityId,
      'parentEntityType': parentEntityType,
      'sessionId': sessionId,
      'tenant': 'REELS',
    };
  }

  @override
  List<Object?> get props => [
        actionType,
        entityType,
        screenName,
        positionId,
        entityId,
        userId,
        timestamp,
        xPos,
        yPos,
        parentEntityId,
        parentEntityType,
        sessionId,
      ];

  Impression copyWith({
    DateTime? timestamp,
    String? userId,
    String? entityType,
    String? entityId,
    String? screenName,
    ImpressionActionType? actionType,
    String? positionId,
    int? xPos,
    int? yPos,
    String? parentEntityId,
    String? parentEntityType,
    String? sessionId,
  }) {
    return Impression(
      timestamp: timestamp ?? this.timestamp,
      userId: userId ?? this.userId,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      screenName: screenName ?? this.screenName,
      actionType: actionType ?? this.actionType,
      positionId: positionId ?? this.positionId,
      xPos: xPos ?? this.xPos,
      yPos: yPos ?? this.yPos,
      parentEntityId: parentEntityId ?? this.parentEntityId,
      parentEntityType: parentEntityType ?? this.parentEntityType,
      sessionId: sessionId ?? this.sessionId,
    );
  }

  @override
  String toString() {
    return 'Impression{entityType: $entityType, screenName: $screenName}';
  }
}

enum ImpressionActionType { view, click }

class ImpressionDTO extends Equatable {
  final String userId;
  final String entityType;
  final String entityId;
  final String screenName;
  final ImpressionActionType actionType;
  final String positionId;
  final int? xPos;
  final int? yPos;
  final String? parentEntityId;
  final String? parentEntityType;
  final String sessionId;

  const ImpressionDTO({
    required this.userId,
    required this.entityType,
    required this.entityId,
    required this.screenName,
    required this.actionType,
    required this.positionId,
    this.xPos,
    this.yPos,
    this.parentEntityId,
    this.parentEntityType,
    required this.sessionId,
  });

  Impression toImpression() {
    return Impression(
      timestamp: DateTime.now(),
      userId: userId,
      entityType: entityType,
      entityId: entityId,
      screenName: screenName,
      actionType: actionType,
      positionId: positionId,
      xPos: xPos,
      yPos: yPos,
      parentEntityId: parentEntityId,
      parentEntityType: parentEntityType,
      sessionId: sessionId,
    );
  }

  ImpressionDTO copyWith({
    String? userId,
    String? entityType,
    String? entityId,
    String? screenName,
    ImpressionActionType? actionType,
    String? positionId,
    int? xPos,
    int? yPos,
    String? parentEntityId,
    String? parentEntityType,
    String? sessionId,
  }) {
    return ImpressionDTO(
      userId: userId ?? this.userId,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      screenName: screenName ?? this.screenName,
      actionType: actionType ?? this.actionType,
      positionId: positionId ?? this.positionId,
      xPos: xPos ?? this.xPos,
      yPos: yPos ?? this.yPos,
      parentEntityId: parentEntityId ?? this.parentEntityId,
      parentEntityType: parentEntityType ?? this.parentEntityType,
      sessionId: sessionId ?? this.sessionId,
    );
  }

  @override
  List<Object?> get props => [
        userId,
        entityType,
        entityId,
        screenName,
        actionType,
        positionId,
        xPos,
        yPos,
        parentEntityId,
        parentEntityType,
        sessionId,
      ];
}
