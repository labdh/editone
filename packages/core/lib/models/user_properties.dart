import 'package:equatable/equatable.dart';

class UserPropertiesRequest {
  final String userId;
  final List<UserPropertyType> types;

  UserPropertiesRequest({
    required this.userId,
    required this.types,
  });

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'types': types.map((e) => e.name).toList(),
    };
  }
}

enum UserPropertyType {
  notificationEnabled,
  matureContentConsent,
  installedApps,
  reelsAppActivated,
  reelsAppL1Activated,
  reelsAppL2Activated,
  showsAppActivated,
  showsAppL1Activated,
  showsAppL2Activated,
  reelsActivatedShows,
  reelsL1ActivatedShows,
  reelsL2ActivatedShows,
  activatedShows,
  l1ActivatedShows,
  l2ActivatedShows,
  showWatchTimeMS,
  appWatchTimeMS,
  unknown;

  static UserPropertyType fromString(String type) {
    switch (type) {
      case 'NOTIFICATION_ENABLED':
        return UserPropertyType.notificationEnabled;
      case 'MATURE_CONTENT_CONSENT':
        return UserPropertyType.matureContentConsent;
      case 'INSTALLED_APPS':
        return UserPropertyType.installedApps;
      case 'REELS_APP_ACTIVATED':
        return UserPropertyType.reelsAppActivated;
      case 'REELS_APP_L1_ACTIVATED':
        return UserPropertyType.reelsAppL1Activated;
      case 'REELS_ACTIVATED_SHOWS':
        return UserPropertyType.reelsActivatedShows;
      case 'REELS_L1_ACTIVATED_SHOWS':
        return UserPropertyType.reelsL1ActivatedShows;
      case 'SHOW_WATCH_TIME_MS':
        return UserPropertyType.showWatchTimeMS;
      case 'APP_WATCH_TIME_MS':
        return UserPropertyType.appWatchTimeMS;
      case 'REELS_APP_L2_ACTIVATED':
        return UserPropertyType.reelsAppL2Activated;
      case 'REELS_L2_ACTIVATED_SHOWS':
        return UserPropertyType.reelsL2ActivatedShows;
      case 'ACTIVATED_SHOWS':
        return UserPropertyType.activatedShows;
      case 'L1_ACTIVATED_SHOWS':
        return UserPropertyType.l1ActivatedShows;
      case 'L2_ACTIVATED_SHOWS':
        return UserPropertyType.l2ActivatedShows;
      case 'SHOWS_APP_ACTIVATED':
        return UserPropertyType.showsAppActivated;
      case 'SHOWS_APP_L1_ACTIVATED':
        return UserPropertyType.showsAppL1Activated;
      case 'SHOWS_APP_L2_ACTIVATED':
        return UserPropertyType.showsAppL2Activated;
      default:
        return UserPropertyType.unknown;
    }
  }

  String get name {
    switch (this) {
      case UserPropertyType.notificationEnabled:
        return 'NOTIFICATION_ENABLED';
      case UserPropertyType.matureContentConsent:
        return 'MATURE_CONTENT_CONSENT';
      case UserPropertyType.installedApps:
        return 'INSTALLED_APPS';
      case UserPropertyType.reelsAppActivated:
        return 'REELS_APP_ACTIVATED';
      case UserPropertyType.reelsAppL1Activated:
        return 'REELS_APP_L1_ACTIVATED';
      case UserPropertyType.reelsActivatedShows:
        return 'REELS_ACTIVATED_SHOWS';
      case UserPropertyType.reelsL1ActivatedShows:
        return 'REELS_L1_ACTIVATED_SHOWS';
      case UserPropertyType.showWatchTimeMS:
        return 'SHOW_WATCH_TIME_MS';
      case UserPropertyType.appWatchTimeMS:
        return 'APP_WATCH_TIME_MS';
      case UserPropertyType.reelsAppL2Activated:
        return 'REELS_APP_L2_ACTIVATED';
      case UserPropertyType.reelsL2ActivatedShows:
        return 'REELS_L2_ACTIVATED_SHOWS';
      case UserPropertyType.activatedShows:
        return 'ACTIVATED_SHOWS';
      case UserPropertyType.l1ActivatedShows:
        return 'L1_ACTIVATED_SHOWS';
      case UserPropertyType.l2ActivatedShows:
        return 'L2_ACTIVATED_SHOWS';
      case UserPropertyType.showsAppActivated:
        return 'SHOWS_APP_ACTIVATED';
      case UserPropertyType.showsAppL1Activated:
        return 'SHOWS_APP_L1_ACTIVATED';
      case UserPropertyType.showsAppL2Activated:
        return 'SHOWS_APP_L2_ACTIVATED';
      default:
        return 'UNKNOWN';
    }
  }
}

class UserPropertiesUpdateRequest extends Equatable {
  final String userId;
  final List<TypedUserProperty> properties;

  UserPropertiesUpdateRequest({required this.userId, required this.properties});

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'properties': properties.map((property) => property.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props => [userId, properties];
}

class TypedUserProperty extends Equatable {
  final UserPropertyType type;
  final String value;

  TypedUserProperty({
    required this.type,
    required this.value,
  });

  Map<String, dynamic> toJson() {
    return {
      'type': type.name, // Or another appropriate representation
      'value': value,
    };
  }

  @override
  String toString() {
    return 'TypedUserProperty{type: $type}';
  }

  TypedUserProperty.fromJson(Map<String, dynamic> json)
      : type = UserPropertyType.fromString(json['type'] as String),
        value = json['value'] as String;

  @override
  List<Object?> get props => [type, value];
}
