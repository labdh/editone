import 'dart:convert';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:core/core.dart';
import 'package:core/network/utils.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:dio_http2_adapter/dio_http2_adapter.dart';
import 'package:dio_smart_retry/dio_smart_retry.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:retry/retry.dart';

enum HttpMethod {
  connect,
  delete,
  get,
  head,
  options,
  patch,
  post,
  put,
  trace,
}

class HttpClient {
  BaseOptions options = BaseOptions(
    receiveDataWhenStatusError: true,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  );
  final String baseUrl;
  final bool http2Enabled;
  final Future<String?> Function(bool) token;
  final String Function() sessionId;

  late Dio _dio;
  String userAgent = 'Reels/0.0.0';
  String locale = 'US';
  void Function({required Map<String, dynamic> data, required bool isError}) eventLogger;

  HttpClient({
    required this.baseUrl,
    required this.token,
    required this.sessionId,
    this.http2Enabled = false,
    BaseOptions? options,
    required this.eventLogger,
  }) {
    _dio = Dio(options);

    if (options != null) {
      _dio.options = options;
    }

    // Add interceptor to retry requests
    final interceptors = <Interceptor>[
      RetryInterceptor(
        dio: _dio,
        retryDelays: const [
          Duration(milliseconds: 1000),
          Duration(milliseconds: 2000),
          Duration(milliseconds: 5000),
        ],
      )
    ];

    _dio.interceptors.addAll(interceptors);

    if (http2Enabled) {
      _dio.httpClientAdapter = Http2Adapter(
        ConnectionManager(),
        fallbackAdapter: IOHttpClientAdapter(),
      );
    }
  }

  //Awaits initialization of the necessary properties
  Future<void> init({BuildContext? context}) async {
    await setUserAgent(context);
  }

  bool _validateSuccessStatusCode(int? statusCode) {
    return statusCode != null && statusCode < 400;
  }

  Future<String> getDeviceInfo() async {
    final deviceInfo = DeviceInfoPlugin();

    if (Platform.isIOS) {
      final iosInfo = await deviceInfo.iosInfo;
      return '${iosInfo.name} (${iosInfo.systemVersion})';
    } else if (Platform.isAndroid) {
      final androidInfo = await deviceInfo.androidInfo;
      return '${androidInfo.model} (${androidInfo.version.sdkInt})';
    } else {
      return 'Unknown';
    }
  }

  Future<void> setUserAgent(BuildContext? context) async {
    final userAgentProperties = <String, String>{};
    final packageInfoFuture = PackageInfo.fromPlatform();
    final connectivityResultFuture = Connectivity().checkConnectivity();
    final deviceInfoFuture = getDeviceInfo();
    final countryCodeFuture = getCountryISOCode();

    userAgentProperties['OS'] = Platform.operatingSystem;
    userAgentProperties['Country'] = locale;
    userAgentProperties['sessionId'] = sessionId();
    userAgentProperties['Platform'] = Platform.operatingSystem;

    final deviceInfo = await deviceInfoFuture;
    userAgentProperties['Device'] = deviceInfo;

    final packageInfo = await packageInfoFuture;
    userAgentProperties['App'] = packageInfo.packageName;
    userAgentProperties['Version'] = packageInfo.version;

    final connectivityResult = await connectivityResultFuture;
    userAgentProperties['Network'] = connectivityResult.map((e) => e.name).join('.');

    userAgentProperties['Country'] = await countryCodeFuture;
    locale = await countryCodeFuture;

    if (context != null && context.mounted) {
      userAgentProperties['DPR'] = MediaQuery.devicePixelRatioOf(context).toString();
      userAgentProperties['Height'] = ((MediaQuery.sizeOf(context).height * 100).round() / 100).toString();
      userAgentProperties['Width'] = ((MediaQuery.sizeOf(context).width * 100).round() / 100).toString();
    }

    userAgent = userAgentProperties.entries.map((e) => sanitizeHeader('${e.key}:${e.value}')).join(', ');
  }

  bool isEmpty(dynamic data) {
    return data == null || (data is String && data.isEmpty);
  }

  String prepareURL(
    String baseUrl,
    String path, {
    Map<String, dynamic>? parameters,
  }) {
    var url = baseUrl + path;
    final pattern = RegExp('{(.*?)}');
    url = url.replaceAllMapped(pattern, (match) {
      final parameterName = match.group(1);
      if (parameterName == null) return '';
      final parameterValue = parameters?[parameterName]?.toString() ?? '';
      parameters?.remove(parameterName);
      return parameterValue;
    });
    return Uri.parse(url).replace(queryParameters: parameters).toString();
  }

  Future<Options> getOptions() async {
    final requestToken = await token(false);
    final headers = {
      HttpHeaders.contentTypeHeader: ContentType.json.mimeType,
      HttpHeaders.authorizationHeader: 'Bearer $requestToken',
      HttpHeaders.userAgentHeader: userAgent,
      'X-Tenant': 'reels',
      'X-Country': locale,
      'X-Session-Id': sessionId,
    };
    return Options(headers: headers, followRedirects: false);
  }

  Future<T?> get<T>(
    String path, {
    Map<String, dynamic>? parameters,
    ResponseType? responseType,
    int maxAttempts = 1,
    Duration maxDelay = const Duration(milliseconds: 1500),
  }) async {
    try {
      final url = prepareURL(baseUrl, path, parameters: parameters);
      final options = await getOptions();
      if (responseType != null) {
        options.responseType = responseType;
      }

      options
        ..followRedirects = false
        ..validateStatus = _validateSuccessStatusCode;

      var response = await _performHttpRequest(
        requestFunc: () => _dio.get<T>(url, options: options),
        path: baseUrl + path,
        method: HttpMethod.get,
        maxAttempts: maxAttempts,
        maxDelay: maxDelay,
      );

      var i = 0;
      while ((response.statusCode == 307) || (response.statusCode == 301) && i < 5) {
        i++;
        final location = response.headers.value(HttpHeaders.locationHeader);
        if (location != null) {
          response = await _performHttpRequest(
            requestFunc: () => _dio.get(
              location,
              options: options,
            ),
            path: baseUrl + path,
            method: HttpMethod.get,
          );
        }
        if (i == 5 && ((response.statusCode == 307) || (response.statusCode == 301))) {
          throw DashException(
            'Detected recursion loop',
            dashExceptionType: DashExceptionType.redirectRecursionDetected,
          );
        }
      }

      return response.data;
    } on DioException catch (e) {
      throw await _handleException(
        e,
        path,
        HttpMethod.get,
        parameters: parameters,
      );
    }
  }

  Future<T?> post<T>(
    String path,
    dynamic body, {
    Map<String, dynamic>? parameters,
    Options? customOptions,
    int maxAttempts = 1,
    Duration maxDelay = const Duration(milliseconds: 1500),
  }) async {
    try {
      final options = (customOptions ?? await getOptions())
        ..followRedirects = false
        ..validateStatus = _validateSuccessStatusCode;

      var response = await _performHttpRequest(
        requestFunc: () => _dio.post<T>(
          prepareURL(baseUrl, path, parameters: parameters),
          options: options,
          data: body,
        ),
        path: baseUrl + path,
        method: HttpMethod.post,
        payload: body,
        maxAttempts: maxAttempts,
        maxDelay: maxDelay,
      );

      var i = 0;
      while ((response.statusCode == 307) || (response.statusCode == 301) && i < 5) {
        i++;
        final location = response.headers.value(HttpHeaders.locationHeader);
        if (location != null) {
          response = await _performHttpRequest(
            requestFunc: () => _dio.post(
              location,
              options: options,
              data: body,
            ),
            path: baseUrl + path,
            method: HttpMethod.post,
            payload: body,
          );
        }
        if (i == 5 && ((response.statusCode == 307) || (response.statusCode == 301))) {
          throw DashException(
            'Detected recursion loop',
            dashExceptionType: DashExceptionType.redirectRecursionDetected,
          );
        }
      }

      return response.data;
    } on DioException catch (e) {
      throw await _handleException(
        e,
        path,
        HttpMethod.post,
        parameters: parameters,
      );
    }
  }

  Future<T> delete<T>(
    String path,
    dynamic body, {
    Map<String, dynamic>? parameters,
    int maxAttempts = 1,
    Duration maxDelay = const Duration(milliseconds: 1500),
  }) async {
    try {
      final options = await getOptions();

      options
        ..followRedirects = false
        ..validateStatus = _validateSuccessStatusCode;

      var response = await _performHttpRequest(
        requestFunc: () => _dio.delete<T>(
          prepareURL(baseUrl, path, parameters: parameters),
          options: options,
          data: body,
        ),
        path: baseUrl + path,
        method: HttpMethod.delete,
        payload: body,
        maxAttempts: maxAttempts,
        maxDelay: maxDelay,
      );

      var i = 0;
      while ((response.statusCode == 307) || (response.statusCode == 301) && i < 5) {
        i++;
        final location = response.headers.value(HttpHeaders.locationHeader);
        if (location != null) {
          response = await _performHttpRequest(
            requestFunc: () => _dio.delete<T>(
              location,
              options: options,
              data: body,
            ),
            path: baseUrl + path,
            method: HttpMethod.delete,
            payload: body,
          );
        }
        if (i == 5 && ((response.statusCode == 307) || (response.statusCode == 301))) {
          throw DashException(
            'Detected recursion loop',
            dashExceptionType: DashExceptionType.redirectRecursionDetected,
          );
        }
      }

      return response.data as T;
    } on DioException catch (e) {
      throw await _handleException(
        e,
        path,
        HttpMethod.delete,
        parameters: parameters,
      );
    }
  }

  Future<T?> put<T>(
    String path,
    dynamic body, {
    Map<String, dynamic>? parameters,
    Options? customOptions,
    int maxAttempts = 1,
    Duration maxDelay = const Duration(milliseconds: 1500),
  }) async {
    try {
      final options = customOptions ?? await getOptions()
        ..followRedirects = false
        ..validateStatus = _validateSuccessStatusCode;

      var response = await _performHttpRequest(
        requestFunc: () => _dio.put<T>(
          prepareURL(baseUrl, path, parameters: parameters),
          options: options,
          data: body,
        ),
        maxAttempts: maxAttempts,
        maxDelay: maxDelay,
        path: baseUrl + path,
        method: HttpMethod.put,
        payload: body,
      );

      var i = 0;
      while ((response.statusCode == 307) || (response.statusCode == 301) && i < 5) {
        i++;
        final location = response.headers.value(HttpHeaders.locationHeader);
        if (location != null) {
          response = await _performHttpRequest(
            requestFunc: () => _dio.put<T>(
              location,
              options: options,
              data: body,
            ),
            path: baseUrl + path,
            method: HttpMethod.put,
            payload: body,
          );
        }
        if (i == 5 && ((response.statusCode == 307) || (response.statusCode == 301))) {
          throw DashException(
            'Detected recursion loop',
            dashExceptionType: DashExceptionType.redirectRecursionDetected,
          );
        }
      }

      return response.data;
    } on DioException catch (e) {
      throw await _handleException(
        e,
        path,
        HttpMethod.post,
        parameters: parameters,
      );
    }
  }

  bool retryIf(Exception e) {
    return e is DioException && e.type != DioExceptionType.badResponse && e.type != DioExceptionType.badCertificate;
  }

  Future<T> _performHttpRequest<T>({
    required String path,
    required HttpMethod method,
    required Future<T> Function() requestFunc,
    Object? payload,
    int maxAttempts = 1,
    Duration maxDelay = const Duration(milliseconds: 1500),
  }) async {
    final initTimestamp = DateTime.now().millisecondsSinceEpoch;

    T response;
    try {
      response = await retry(
        requestFunc,
        maxAttempts: maxAttempts,
        maxDelay: maxDelay,
        retryIf: retryIf,
      );
    } on DioException catch (e) {
      logger.e(e.message, error: e.error, stackTrace: e.stackTrace);
      final stopTimestamp = DateTime.now().millisecondsSinceEpoch;

      eventLogger(
        data: {
          'statusCode': e.response?.statusCode,
          'path': path,
          'httpMethod': method.toString().replaceAll('HttpMethod.', '').toUpperCase(),
          'message': e.message,
          'duration': stopTimestamp - initTimestamp,
          'error': e.toString(),
          'exceptionType': e.type
        },
        isError: true,
      );
      rethrow;
    }

    final stopTimestamp = DateTime.now().millisecondsSinceEpoch;

    if (response is Response<dynamic>) {
      if (response.statusCode == 404) {
        eventLogger(
          data: {
            'statusCode': response.statusCode,
            'path': path,
            'httpMethod': method.toString().replaceAll('HttpMethod.', '').toUpperCase(),
            'message': 'Not Found',
            'duration': stopTimestamp - initTimestamp,
            'exceptionType': DashExceptionType.notFound.name
          },
          isError: true,
        );

        throw DashException('Not Found', dashExceptionType: DashExceptionType.notFound);
      }

      eventLogger(
        data: {
          'path': path,
          'method': method.toString().replaceAll('HttpMethod.', '').toUpperCase(),
          'duration': stopTimestamp - initTimestamp,
          'statusCode': response.statusCode,
          'responsePayload': (response.statusCode ?? 200) > 299 ? response.data.toString() : '',
          'requestPayloadSize': payload != null ? utf8.encode(jsonEncode(payload)).length : 0
        },
        isError: false,
      );
    }
    return response;
  }

  Future<T> externalPost<T>(
    String path,
    dynamic body, {
    Map<String, dynamic>? parameters,
    int maxAttempts = 1,
    Duration maxDelay = const Duration(milliseconds: 1500),
  }) async {
    try {
      final response = await _performHttpRequest(
        requestFunc: () => _dio.post<T>(
          path,
          options: Options(
            headers: {
              HttpHeaders.contentTypeHeader: ContentType.json.mimeType,
            },
            receiveTimeout: const Duration(seconds: 30),
            sendTimeout: const Duration(seconds: 30),
          ),
          data: body,
        ),
        path: path,
        method: HttpMethod.post,
        payload: body,
        maxAttempts: maxAttempts,
        maxDelay: maxDelay,
      );

      return response.data as T;
    } on DioException catch (e) {
      throw await _handleException(
        e,
        path,
        HttpMethod.post,
        parameters: parameters,
      );
    }
  }

  Future<DashException> _handleException(
    DioException e,
    String path,
    HttpMethod method, {
    Map<String, dynamic>? parameters,
  }) async {
    if (kDebugMode) {
      print('Error while making API Call: \npath: $path \nmethod: ${method.name} \nerror: ${e.error.toString()} '
          '\nstacktrace: ${e.stackTrace}');
    }

    if (e.response?.statusCode == 401) {
      //Force refresh token
      await token(true);
    }

    final debugDataMap = {
      'path': e.requestOptions.uri.toString(),
      'message': e.message ?? '',
      'method': method.name,
      'type': e.type.name,
      'parameters': parameters?.toString() ?? '',
      'requestBody': e.requestOptions.data?.toString() ?? '',
      'responseStatusCode': e.response?.statusCode.toString() ?? '',
    };

    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return DashException(
        'Connection timeout',
        dashExceptionType: DashExceptionType.timeout,
        debugData: debugDataMap,
      );
    } else if ((await Connectivity().checkConnectivity()).firstOrNull == ConnectivityResult.none) {
      return DashException(
        'No internet Connection',
        dashExceptionType: DashExceptionType.noConnectivity,
        debugData: debugDataMap,
      );
    } else if (e.type == DioExceptionType.badResponse) {
      return DashException(
        'Bad Response',
        dashExceptionType: DashExceptionType.serverError,
        debugData: debugDataMap,
      );
    } else {
      if (e.message?.toLowerCase().contains('connection reset') ?? false) {
        return DashException(
          'Connection Reset',
          dashExceptionType: DashExceptionType.connectionReset,
          debugData: debugDataMap,
        );
      } else if (e.message?.toLowerCase().contains('connection abort') ?? false) {
        return DashException(
          'Connection Abort',
          dashExceptionType: DashExceptionType.connectionAbort,
          debugData: debugDataMap,
        );
      } else if (e.message?.toLowerCase().contains('connection closed') ?? false) {
        return DashException(
          'Connection Closed',
          dashExceptionType: DashExceptionType.connectionClosed,
          debugData: debugDataMap,
        );
      } else if (e.message?.toLowerCase().contains('host lookup failed') ?? false) {
        return DashException(
          'Failed Host Lookup',
          dashExceptionType: DashExceptionType.hostLookUpFailed,
          debugData: debugDataMap,
        );
      }
    }
    return DashException(
      'Unknown Error',
      dashExceptionType: DashExceptionType.unknown,
      debugData: debugDataMap,
    );
  }

  Future<T> externalGet<T>(
    String path, {
    Map<String, dynamic>? parameters,
    int maxAttempts = 1,
    Duration maxDelay = const Duration(milliseconds: 1500),
  }) async {
    try {
      final response = await _performHttpRequest(
        requestFunc: () => _dio.get<T>(
          path,
          options: Options(
            headers: {
              HttpHeaders.contentTypeHeader: ContentType.json.mimeType,
            },
            sendTimeout: const Duration(seconds: 30),
            receiveTimeout: const Duration(seconds: 30),
          ),
        ),
        path: path,
        method: HttpMethod.get,
        maxAttempts: maxAttempts,
        maxDelay: maxDelay,
      );

      return response.data as T;
    } on DioException catch (e) {
      throw await _handleException(
        e,
        path,
        HttpMethod.get,
        parameters: parameters,
      );
    }
  }
}
