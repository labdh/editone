import 'package:core/constants/endpoints.dart';
import 'package:core/models/reel_history.dart';
import 'package:core/models/show_user_history.dart';
import 'package:core/network/http_client.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';

HttpClient httpClient = GetIt.instance<HttpClient>();

Future<void> updateUserHistory(ReelHistoryDTO history) async {
  const path = '$reelApiPrefix$apiPrefix$v1Prefix$historyPrefix';
  await httpClient.post(
    path,
    history.toJson(),
  );
}

Future<List<ShowUserHistory>> fetchUserHistory() async {
  const path = '$reelApiPrefix$apiPrefix$v1Prefix$historyPrefix';
  final dynamic response = await httpClient.get(path);
  return compute(
      (response) => (response as List<dynamic>)
          .map((e) => ShowUserHistory.fromJson(e as Map<String, dynamic>))
          .toList(),
      response);
}
