import '../user_properties.dart';

class UserPropertiesUpdateRequest {
  final String userId;
  final List<TypedUserProperty> properties;

  UserPropertiesUpdateRequest({required this.userId, required this.properties});

  Map<String, dynamic> toJson() => {
        "userId": userId,
        "properties": properties.map((e) => e.toJson()).toList(),
      };
}
