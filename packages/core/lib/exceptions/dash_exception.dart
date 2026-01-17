class DashException implements Exception {
  final String message;
  final DashExceptionType dashExceptionType;
  Map<String, String> debugData;

  DashException(
    this.message, {
    required this.dashExceptionType,
    this.debugData = const {},
  });

  @override
  String toString() {
    return 'DashException{message: $message, dashExceptionType: $dashExceptionType}';
  }
}

enum DashExceptionType {
  noConnectivity,
  serverError,
  timeout,
  notFound,
  unAuthorized,
  connectionClosed,
  connectionReset,
  connectionAbort,
  hostLookUpFailed,
  unknown,
  redirectRecursionDetected,
  badCertificate;

  String get name {
    switch (this) {
      case DashExceptionType.noConnectivity:
        return 'noConnectivity';
      case DashExceptionType.serverError:
        return 'serverError';
      case DashExceptionType.timeout:
        return 'timeout';
      case DashExceptionType.notFound:
        return 'notFound';
      case DashExceptionType.unAuthorized:
        return 'unAuthorized';
      case DashExceptionType.connectionClosed:
        return 'connectionClosed';
      case DashExceptionType.connectionReset:
        return 'connectionReset';
      case DashExceptionType.connectionAbort:
        return 'connectionAbort';
      case DashExceptionType.hostLookUpFailed:
        return 'hostLookUpFailed';
      case DashExceptionType.unknown:
        return 'unknown';
      case DashExceptionType.redirectRecursionDetected:
        return 'redirectRecursionDetected';
      case DashExceptionType.badCertificate:
        return 'badCertificate';
    }
  }

  static DashExceptionType fromString(String name) {
    switch (name) {
      case 'noConnectivity':
        return DashExceptionType.noConnectivity;
      case 'serverError':
        return DashExceptionType.serverError;
      case 'timeout':
        return DashExceptionType.timeout;
      case 'notFound':
        return DashExceptionType.notFound;
      case 'unAuthorized':
        return DashExceptionType.unAuthorized;
      case 'connectionClosed':
        return DashExceptionType.connectionClosed;
      case 'connectionReset':
        return DashExceptionType.connectionReset;
      case 'connectionAbort':
        return DashExceptionType.connectionAbort;
      case 'hostLookUpFailed':
        return DashExceptionType.hostLookUpFailed;
      case 'unknown':
        return DashExceptionType.unknown;
      case 'redirectRecursionDetected':
        return DashExceptionType.redirectRecursionDetected;
      case 'badCertificate':
        return DashExceptionType.badCertificate;
      default:
        return DashExceptionType.unknown;
    }
  }
}
