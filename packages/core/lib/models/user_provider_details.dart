import 'package:equatable/equatable.dart';

enum ProviderType {
  gmail,
  apple,
  facebook,
  email,
  phone,
  anonymous,
  unkown;

  String get name => switch (this) {
        ProviderType.gmail => 'GMAIL',
        ProviderType.apple => 'APPLE',
        ProviderType.facebook => 'FACEBOOK',
        ProviderType.email => 'EMAIL',
        ProviderType.phone => 'PHONE',
        ProviderType.anonymous => 'ANONYMOUS',
        ProviderType.unkown => 'UNKOWN'
      };

  String get firebaseProviderId => switch (this) {
        ProviderType.gmail => 'google.com',
        ProviderType.apple => 'apple.com',
        ProviderType.facebook => 'facebook.com',
        ProviderType.email => 'password',
        ProviderType.phone => 'phone',
        ProviderType.anonymous => '',
        ProviderType.unkown => ''
      };

  static ProviderType fromString(String type) => switch (type) {
        'GMAIL' => ProviderType.gmail,
        'APPLE' => ProviderType.apple,
        'FACEBOOK' => ProviderType.facebook,
        'EMAIL' => ProviderType.email,
        'PHONE' => ProviderType.phone,
        'ANONYMOUS' => ProviderType.anonymous,
        _ => ProviderType.unkown,
      };
}

class UserProviderDetails extends Equatable {
  UserProviderDetails({
    required this.userId,
    required this.providerId,
    required this.providerType,
    required this.email,
    required this.providerUID,
  });

  final String userId;
  final String providerId;
  final ProviderType providerType;
  final String email;
  final String providerUID;

  factory UserProviderDetails.fromJson(dynamic json) => UserProviderDetails(
      userId: json['userId'] as String,
      providerId: json['providerId'] as String,
      providerType: ProviderType.fromString(json['providerType'] as String),
      email: json['email'] as String,
      providerUID: json['providerUID'] as String);

  Map<String, dynamic> toJson() => {
        'userId': this.userId,
        'providerId': this.providerId,
        'providerType': this.providerType.name,
        'email': this.email,
        'providerUID': this.providerUID
      };

  @override
  List<Object?> get props => [
        userId,
        providerId,
        providerType,
        email,
        providerUID,
      ];
}
