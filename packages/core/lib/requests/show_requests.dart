import 'package:core/constants/endpoints.dart';
import 'package:core/logger.dart';
import 'package:core/models/explore_show.dart';
import 'package:core/models/show.dart';
import 'package:core/network/http_client.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';

HttpClient httpClient = GetIt.instance<HttpClient>();

Future<Show> getShowByIdReq(String showId) async {
  const path = '$reelApiPrefix$apiPrefix$v1Prefix$showPrefix/';
  final Map<String, dynamic>? response = await httpClient.post(
    path,
    {'showId': showId},
  );

  return compute(Show.fromJson, response);
}

Future<List<Show>> getShowByClassifierReq(String classifiers) async {
  const path = '$reelApiPrefix$apiPrefix$v1Prefix$showPrefix/classifiers';
  final List<dynamic>? response = await httpClient.post(
    path,
    {'showClassifiers': classifiers},
  );
  return compute((response) => (response ?? []).map((show) => Show.fromJson(show)).toList(), response);
}

Future<List<Show>> getHistoryShowsReq() async {
  const path = '$reelApiPrefix$apiPrefix$v1Prefix$showPrefix/history';
  final List<dynamic>? response = await httpClient.get(path);
  return compute ((response) => (response ?? []).map((show) => Show.fromJson(show)).toList(), response);
}

Future<List<ExploreShow>> getExploreShowsReq() async {
  try {
    final response = await httpClient.get<List<dynamic>>(
      '$reelApiPrefix$apiPrefix$v1Prefix$showPrefix$exploreShowPrefix',
    );
    logger.i('Layout fetched successfully :: $response');
    return compute((response) => (response ?? []).map((show) => ExploreShow.fromJson(show)).toList(), response) ;
  } catch (exception) {
    logger.e('Unable to fetch Layout', error: exception);
    rethrow;
  }
}

Future<Show> getNextShowReq(String showId) async {
  final Map<String, dynamic>? response = await httpClient.get(
    '$reelApiPrefix$apiPrefix$v1Prefix$showPrefix$nextShowPrefix/{showId}',
    parameters: {'showId': showId},
  );

  return compute(Show.fromJson, response);
}
