import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:dio_http2_adapter/dio_http2_adapter.dart';
import 'package:flutter/material.dart';

class ImageHttpClient {
  static ImageHttpClient? instance;
  static late final Dio _dio;
  static bool _http2Enabled = false;

  static bool get http2Enabled => _http2Enabled;

  ImageHttpClient._internal();

  factory ImageHttpClient({bool http2Enabled = false}) {
    if (instance == null) {
      _dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 10),
        ),
      );
      if (http2Enabled) {
        _http2Enabled = true;
        debugPrint("HTTP2 Enabled for images");
        _dio.httpClientAdapter = Http2Adapter(
          ConnectionManager(),
          fallbackAdapter: IOHttpClientAdapter(),
        );
      }
      instance = ImageHttpClient._internal();
    }
    return instance!;
  }

  Future<Response<ResponseBody>> get(
    String url, {
    Map<String, dynamic>? headers,
    ResponseType responseType = ResponseType.stream,
    CancelToken? cancelToken,
  }) async {
    return _dio.get<ResponseBody>(
      url,
      options: Options(
        headers: headers,
        responseType: responseType,
      ),
      cancelToken: cancelToken,
    );
  }
}
