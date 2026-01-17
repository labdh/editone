import 'package:core/constants/app_variable.dart';
import 'package:core/core.dart';
import 'package:flutter_flavor/flutter_flavor.dart';
import 'package:get_it/get_it.dart';

import '../models/impression.dart';

HttpClient httpClient = GetIt.instance<HttpClient>();

Future<void> sendImpressionDataReq(List<Impression> impressions) async {
  try {
    final path = FlavorConfig.instance.variables[AppVariable.trackEndpoint.name]! as String;
    await httpClient.externalPost('$path/api/impression/reel', impressions.map((e) => e.toJson()).toList());
  } catch (exception) {
    logger.e('Unable to send impressions', error: exception);
    rethrow;
  }
}
