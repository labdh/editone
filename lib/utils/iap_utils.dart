import 'dart:io';

import 'package:analytics/analytics.dart';
import 'package:analytics/services/analytics_service.dart';
import 'package:core/enums/store_product_enum.dart';
import 'package:core/models/product.dart';
import 'package:flutter/cupertino.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

AnalyticsEvent eventFromPurchaseState(PurchaseStatus purchaseStatus) {
  if (purchaseStatus == PurchaseStatus.pending) {
    return AnalyticsEvent.paymentPending;
  } else if (purchaseStatus == PurchaseStatus.error) {
    return AnalyticsEvent.paymentError;
  } else if (purchaseStatus == PurchaseStatus.purchased) {
    return AnalyticsEvent.paymentSuccess;
  } else if (purchaseStatus == PurchaseStatus.canceled) {
    return AnalyticsEvent.paymentCancelled;
  } else {
    return AnalyticsEvent.paymentCancelled;
  }
}

PaymentGateway get paymentGateway {
  if (Platform.isIOS) {
    return PaymentGateway.APP_STORE;
  } else if (Platform.isAndroid) {
    return PaymentGateway.GOOGLE_PLAY;
  } else {
    return PaymentGateway.unknown;
  }
}

int getTimeLeft(Product product) {
  if (product.storeProductDTO.metadata?.expirationDuration == null) {
    return 0;
  } else {
    return product.storeProductDTO.metadata!.expirationDuration! - DateTime.now().millisecondsSinceEpoch;
  }
}

void sendInitiateCheckoutEvent(Product product, BuildContext context) {
  AnalyticsService.instance?.logInitCheckout(
    amount: product.productDetails?.rawPrice ?? product.storeProductDTO.price.toDouble() / 100.0,
    productId: product.id,
    currency: product.productDetails?.currencyCode ?? 'USD',
    parameters: product.data,
  );
}

int getBonusPercentage(Product? product) {
  if (product == null) return 0;
  final bonus = product.storeProductDTO.metadata?.bonus ?? 0;
  final baseAmount = product.coins;

  return (bonus / baseAmount * 100).round();
}

extension ProductExtension on Product {
  double get rawPrice {
    return this.productDetails?.rawPrice ?? this.storeProductDTO.price.toDouble() / 100.0;
  }

  String get currencyCode {
    return this.productDetails?.currencyCode ?? 'USD';
  }

  Map<String, dynamic> get data {
    return {
      AnalyticsProductProperties.title.name: this.title,
      AnalyticsProductProperties.id.name: this.id,
      AnalyticsProductProperties.productType.name: this.productType.name,
      AnalyticsProductProperties.price.name: this.productDetails?.rawPrice,
      AnalyticsProductProperties.currency.name: this.productDetails?.currencyCode ?? 'USD',
      AnalyticsProductProperties.coins.name: this.totalCoins,
      AnalyticsProductProperties.gateway.name: paymentGateway.name,
      AnalyticsProductProperties.displayedPrice.name: this.productDetails?.price,
    };
  }
}
