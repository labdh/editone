import 'package:core/models/requests/user_update_dob_request.dart';
import 'package:core/models/requests/user_update_name_request.dart';
import 'package:core/models/requests/user_update_request.dart';
import 'package:core/models/user_properties.dart';
import 'package:core/requests/user_requests.dart';

class UserRepository {
  Future<void> create() async => await createUser();

  Future<void> update(UserUpdateRequest userUpdateRequest) async => await updateUser(userUpdateRequest);

  Future<void> updateName(UserUpdateNameRequest userUpdateNameRequest) async =>
      await updateUserName(userUpdateNameRequest);

  Future<void> updateDOB(UserUpdateDOBRequest userUpdateDOBRequest) async => await updateUserDOB(userUpdateDOBRequest);

  Future<List<TypedUserProperty>> fetchProperties(List<UserPropertyType> types) async =>
      await fetchUserProperties(types);

  Future<void> updateProperties(UserPropertiesUpdateRequest request) async => await updateUserProperties(request);
}
