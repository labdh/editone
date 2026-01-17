import 'package:core/constants/endpoints.dart';
import 'package:core/models/reel.dart';
import 'package:core/network/http_client.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';

HttpClient httpClient = GetIt.instance<HttpClient>();

Future<Reel?> getReelForId(String reelId) async {
  const path = '$reelApiPrefix$apiPrefix$v1Prefix$reelPrefix/{reelId}';
  final Map<String, dynamic>? response = await httpClient.get(
    path,
    parameters: {'reelId': reelId},
  );
  return response != null ? Reel.fromJson(response) : null;
}

Future<List<Reel>> getReelsForShow(String showId) async {
  const path = '$reelApiPrefix$apiPrefix$v1Prefix$reelPrefix/show/{showId}';
  final List<dynamic>? response = await httpClient.get(
    path,
    parameters: {'showId': showId},
    maxAttempts: 3,
  );

  return compute(
    (response) => response != null
        ? (response)
            .map((reel) => Reel.fromJson(reel as Map<String, dynamic>))
            .toList()
        : List.empty(),
    response,
  );
}
