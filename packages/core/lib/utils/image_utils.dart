import 'dart:async';
import 'dart:io';

import 'package:core/core.dart';
import 'package:core/exceptions/dash_exception.dart';
import 'package:dio/dio.dart';

DashException handleImageException(
  String url, {
  required Object error,
  StackTrace? stackTrace,
  String? source,
  bool sendEvent = true,
  int? durationInMs,
}) {
  dynamic errorToThrow = error;
  final debugDataMap = {
    'url': url,
    'errorMessage': error.toString(),
    'stack': stackTrace.toString(),
    'source': source ?? 'Unknown',
  };
  if (durationInMs != null) {
    debugDataMap['durationInMs'] = durationInMs.toString();
  }
  if (error is DashException) {
    error.debugData = {
      ...error.debugData,
      ...debugDataMap,
    };
    errorToThrow = error;
  } else if (error is SocketException ||
      error is HttpException ||
      error is HandshakeException ||
      error is TlsException ||
      error is TimeoutException ||
      error is DioException) {
    errorToThrow = convertException(error, debugDataMap);
  } else {
    errorToThrow = DashException(
      'Unknown Exception',
      dashExceptionType: DashExceptionType.unknown,
      debugData: debugDataMap,
    );
  }

  return errorToThrow as DashException;
}

DashException convertException(dynamic error, Map<String, String> debugDataMap) {
  if (error is DioException) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return DashException(
          'Connection Timeout',
          dashExceptionType: DashExceptionType.timeout,
        );
      case DioExceptionType.sendTimeout:
        return DashException(
          'Send Timeout',
          dashExceptionType: DashExceptionType.timeout,
        );
      case DioExceptionType.receiveTimeout:
        return DashException(
          'Receive Timeout',
          dashExceptionType: DashExceptionType.timeout,
        );
      case DioExceptionType.badCertificate:
        return DashException(
          'Bad Certificate',
          dashExceptionType: DashExceptionType.badCertificate,
        );
      case DioExceptionType.badResponse:
        return DashException(
          'Bad Response',
          dashExceptionType: DashExceptionType.serverError,
        );
      case DioExceptionType.cancel:
        return DashException(
          'Request Cancelled',
          dashExceptionType: DashExceptionType.timeout,
        );
      case DioExceptionType.connectionError:
        return DashException(
          'Connection Error',
          dashExceptionType: DashExceptionType.connectionClosed,
        );
      default:
    }
  } else if (error.message?.contains('Connection closed') == true ||
      error.message?.contains('Connection failed') == true) {
    return DashException(
      'Connection Closed',
      dashExceptionType: DashExceptionType.connectionClosed,
      debugData: debugDataMap,
    );
  } else if (error.message?.contains('Connection reset') == true) {
    return DashException(
      'Connection Reset',
      dashExceptionType: DashExceptionType.connectionReset,
      debugData: debugDataMap,
    );
  } else if (error.message?.contains('Failed host lookup') == true) {
    return DashException(
      'Failed Host Lookup',
      dashExceptionType: DashExceptionType.hostLookUpFailed,
      debugData: debugDataMap,
    );
  }
  return DashException(
    'Unknown Exception',
    dashExceptionType: DashExceptionType.unknown,
    debugData: debugDataMap,
  );
}
