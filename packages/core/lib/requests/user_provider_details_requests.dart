import 'package:core/constants/endpoints.dart';
import 'package:core/models/user_provider_details.dart';
import 'package:core/network/http_client.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';

HttpClient httpClient = GetIt.instance<HttpClient>();

Future<UserProviderDetails?> getProviderDetailsByProviderUID(
  String uid,
) async {
  const path = '$reelApiPrefix$apiPrefix$v1Prefix$userProviderPrefix/uid/{uid}';
  final Map<String, dynamic>? response = await httpClient.get(
    path,
    maxAttempts: 3,
    parameters: {'uid': uid},
  );
  return compute(
    (response) => response != null && response['provider'] != null
        ? UserProviderDetails.fromJson(
            response['provider'] as Map<String, dynamic>)
        : null,
    response,
  );
}

Future<List<UserProviderDetails>> getProviderDetailsByEmail(
  String email,
) async {
  const String path = '$reelApiPrefix$apiPrefix$v1Prefix$userProviderPrefix/email/{email}';
  final Map<String, dynamic>? response = await httpClient.get(
    path,
    maxAttempts: 3,
    parameters: {'email': email},
  );
  return compute(
    (response) => response != null && response['providers'] != null
        ? (response['providers'] as List<dynamic>)
            .map((provider) => UserProviderDetails.fromJson(provider))
            .toList()
        : List.empty(),
    response,
  );
}

Future<UserProviderDetails?> getProviderDetailsByPhone(
  String phone,
) async {
  const String path = '$reelApiPrefix$apiPrefix$v1Prefix$userProviderPrefix/phone/{phone}';
  final Map<String, dynamic>? response = await httpClient.get(
    path,
    maxAttempts: 3,
    parameters: {'phone': phone},
  );
  return compute(
    (response) => response != null && response['provider'] != null
        ? UserProviderDetails.fromJson(
            response['provider'] as Map<String, dynamic>)
        : null,
    response,
  );
}
