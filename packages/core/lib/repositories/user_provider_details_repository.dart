import 'package:core/models/user_provider_details.dart';
import 'package:core/requests/user_provider_details_requests.dart';

class UserProviderDetailsRepository {
  Future<UserProviderDetails?> fetchByProviderUID(String uid) async => await getProviderDetailsByProviderUID(uid);

  Future<List<UserProviderDetails>> fetchByEmail(String email) async => await getProviderDetailsByEmail(email);

  Future<UserProviderDetails?> fetchByPhone(String phone) async => await getProviderDetailsByPhone(phone);
}
