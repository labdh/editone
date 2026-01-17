import 'dart:async';
import 'dart:convert';

import 'package:analytics/enums/analytics_enum.dart';
import 'package:analytics/services/analytics_service.dart';
import 'package:core/core.dart';
import 'package:core/services/firebase_remote_config.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class FirebaseService {
  factory FirebaseService() {
    if (instance != null) {
      return instance!;
    }
    instance ??= FirebaseService._internal();
    return instance!;
  }

  FirebaseService._internal();

  static FirebaseService? instance;

  Completer? _completer;

  Future<void> init(FirebaseOptions firebaseOptions) async {
    Completer? completer = _completer;
    if (completer == null) {
      completer = Completer();
      _completer = completer;
      _initInternal(firebaseOptions);
    }
    return completer.future;
  }

  void _initInternal(FirebaseOptions firebaseOptions) async {
    await Firebase.initializeApp(
      options: firebaseOptions,
    );

    // Firebase messaging
    unawaited(
      FirebaseMessaging.instance.setDeliveryMetricsExportToBigQuery(true),
    );

    await FirebaseRemoteConfigService().initialize();

    setupCrashlytics();

    _completer!.complete();
  }

  void setupCrashlytics() async {
    final isTestEnv =
        jsonDecode(const String.fromEnvironment('FLAGS', defaultValue: '{}'))['test_env'].toString().toLowerCase() ==
            'true';

    FlutterError.onError = (errorDetails) {
      final Map<String, String> debugDataMap = {};
      bool isFatal = false;
      List<String> errorInfo = ['Library: ${errorDetails.library}', 'Context ${errorDetails.context}'];
      if (kDebugMode && !isTestEnv) {
        FlutterError.dumpErrorToConsole(errorDetails);
      } else {
        if (errorDetails.exception is DashException) {
          // debugDataMap.addAll((errorDetails.exception as DashException).debugDataMap);
          isFatal = false;
        } else {
          isFatal = true;
        }

        List<dynamic> diagnosticNodes = errorDetails.informationCollector?.call().toList() ?? [];

        for (var node in diagnosticNodes) {
          errorInfo.add(node.toDescription().toString());
        }

        FirebaseCrashlytics.instance.recordError(
          errorDetails.exception,
          errorDetails.stack,
          reason: errorDetails.context.toString().replaceAll('Exception caught by $errorDetails', ''),
          fatal: false,
          information: errorInfo,
        );
      }
      sendCrashlyticsEvent(
        isFatal: isFatal,
        error: errorDetails.exception,
        stackTrace: errorDetails.stack,
        library: errorDetails.library,
        context: errorDetails.context,
        diagnosticNodes: errorInfo,
        silent: errorDetails.silent,
        debugDataMap: debugDataMap,
      );
    };

    // Async exceptions
    PlatformDispatcher.instance.onError = (error, stack) {
      final Map<String, String> debugDataMap = {};
      bool isFatal = false;
      if (kDebugMode) {
        logger.e(
          'Error Caught in async exception :: ',
          error: error,
          stackTrace: stack,
        );
      } else {
        // if (error is DashException) {
        //   debugDataMap.addAll(error.debugDataMap);
        //   isFatal = false;
        // } else {
        //   isFatal = true;
        // }
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: false);
      }
      sendCrashlyticsEvent(
        isFatal: isFatal,
        error: error,
        stackTrace: stack,
        debugDataMap: debugDataMap,
      );
      return true;
    };
  }

  void sendCrashlyticsEvent({
    required bool isFatal,
    Object? error,
    StackTrace? stackTrace,
    dynamic library,
    DiagnosticsNode? context,
    List<String>? diagnosticNodes,
    bool? silent,
    Map<String, String> debugDataMap = const {},
  }) {
    AnalyticsService.instance?.sendEvent(AnalyticsEvent.crashlyticsEvent, {
      'exception': error?.runtimeType.toString(),
      'exceptionType': (error is DashException) ? error.dashExceptionType.name : null,
      'error': error?.toString(),
      'stack': stackTrace?.toString(),
      'library': library?.toString(),
      'context': context?.toDescription(),
      'informationCollector': diagnosticNodes?.map((e) => e.toString()).toString(),
      'silent': silent?.toString(),
      'isFatal': isFatal.toString(),
      ...debugDataMap
    });
  }
}
