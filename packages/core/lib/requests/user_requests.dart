import 'package:core/constants/endpoints.dart';
import 'package:core/models/requests/user_update_dob_request.dart';
import 'package:core/models/requests/user_update_name_request.dart';
import 'package:core/models/requests/user_update_request.dart';
import 'package:core/models/user_properties.dart';
import 'package:core/network/http_client.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';

HttpClient httpClient = GetIt.instance<HttpClient>();

Future<void> createUser() async {
  const path = '$reelApiPrefix$apiPrefix$v1Prefix$userPrefix/create';
  await httpClient.post(path, {}, maxAttempts: 3);
}

Future<void> updateUser(UserUpdateRequest userUpdateRequest) async {
  const path = '$reelApiPrefix$apiPrefix$v1Prefix$userPrefix/update';
  await httpClient.post(path, userUpdateRequest, maxAttempts: 3);
}

Future<void> updateUserName(UserUpdateNameRequest userUpdateNameRequest) async {
  const path = '$reelApiPrefix$apiPrefix$v1Prefix$userPrefix/update-name';
  await httpClient.post(path, userUpdateNameRequest, maxAttempts: 3);
}

Future<void> updateUserDOB(UserUpdateDOBRequest userUpdateDOBRequest) async {
  const path = '$reelApiPrefix$apiPrefix$v1Prefix$userPrefix/update-dob';
  await httpClient.post(path, userUpdateDOBRequest, maxAttempts: 3);
}

Future<void> updateUserProperties(UserPropertiesUpdateRequest request) async {
  const path = '$reelApiPrefix$apiPrefix$v1Prefix$userPrefix/properties';
  await httpClient.post(path, request, maxAttempts: 3);
}

Future<List<TypedUserProperty>> fetchUserProperties(List<UserPropertyType> types) async {
  const path = '$reelApiPrefix$apiPrefix$v1Prefix$userPrefix/properties';
  final resp = await httpClient.get(
    path,
    parameters: {'types': types.map((e) => e.name).join(',')},
    maxAttempts: 3,
  );

  return compute(
    (resp) => ((resp as List<dynamic>?) ?? [])
        .map((e) => TypedUserProperty.fromJson(e as Map<String, dynamic>))
        .toList(),
    resp,
  );
}
