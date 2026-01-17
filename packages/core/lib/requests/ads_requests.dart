import 'package:core/constants/endpoints.dart';
import 'package:core/core.dart';
import 'package:core/models/admob.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';

HttpClient httpClient = GetIt.instance<HttpClient>();

Future<InterstitialAdsStatus> fetchAdStatus() async {
  try {
    final response = await httpClient.get<Map<String, dynamic>>(
      '$reelApiPrefix$apiPrefix$v1Prefix$adsPrefix/status',
    );
    return compute(InterstitialAdsStatus.fromJson, response ?? {});
  } catch (exception) {
    logger.e('Unable to fetch ad status', error: exception);
    rethrow;
  }
}
