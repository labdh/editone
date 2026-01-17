import 'package:core/constants/endpoints.dart';
import 'package:core/enums/image_source.dart';
import 'package:core/logger.dart';
import 'package:core/network/http_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';

HttpClient httpClient = GetIt.instance<HttpClient>();

Future<ImageSource> getImageCDNReq() async {
  try {
    final response = await httpClient.get<String>(
      '$readerApiPrefix$imageCDNPrefix',
      responseType: ResponseType.plain,
    );
    final imageSource = compute(ImageSource.fromString, response ?? '');
    if (imageSource == ImageSource.unknown) {
      logger.e('Unknown Image CDN');
      return ImageSource.cloudflare;
    }
    return imageSource;
  } catch (exception) {
    logger.e('Unable to fetch Image CDN', error: exception);
    rethrow;
  }
}
