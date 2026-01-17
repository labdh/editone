import 'package:core/constants/endpoints.dart';
import 'package:core/enums/screen_name.dart';
import 'package:core/logger.dart';
import 'package:core/models/layout.dart';
import 'package:core/network/http_client.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';

HttpClient httpClient = GetIt.instance<HttpClient>();

Future<Layout> getLayoutReq(ScreenName screenName) async {
  try {
    final response = await httpClient.get<Map<String, dynamic>>(
      '$reelApiPrefix$apiPrefix$v1Prefix$layoutPrefix/${screenName.name}',
    );
    return compute(Layout.fromJson, response ?? {});
  } catch (exception) {
    logger.e('Unable to fetch Layout', error: exception);
    rethrow;
  }
}
