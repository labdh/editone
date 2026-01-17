// ignore_for_file: constant_identifier_names

enum StoreProductUnit {
  COIN,
  PASS,
  BOOK,
  unknown,
}

enum PaymentGateway {
  GOOGLE_PLAY,
  APP_STORE,
  STRIPE,
  unknown;

  static PaymentGateway fromString(String value) {
    switch (value) {
      case 'GOOGLE_PLAY':
        return PaymentGateway.GOOGLE_PLAY;
      case 'APP_STORE':
        return PaymentGateway.APP_STORE;
      case 'STRIPE':
        return PaymentGateway.STRIPE;
      default:
        return PaymentGateway.unknown;
    }
  }
}

enum IAPPurchaseRequestSource {
  notification,
  app;

  static IAPPurchaseRequestSource fromString(String value) {
    switch (value) {
      case 'NOTIFICATION':
        return IAPPurchaseRequestSource.notification;
      case 'APP':
        return IAPPurchaseRequestSource.app;
      default:
        return IAPPurchaseRequestSource.app;
    }
  }

  String get name {
    switch (this) {
      case IAPPurchaseRequestSource.notification:
        return 'NOTIFICATION';
      case IAPPurchaseRequestSource.app:
        return 'APP';
    }
  }

  @override
  String toString() {
    return name;
  }
}
