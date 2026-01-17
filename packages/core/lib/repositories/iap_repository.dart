import 'dart:async';
import 'dart:io';

import 'package:core/logger.dart';
import 'package:core/requests/iap_requests.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../enums/store_product_enum.dart';
import '../models/product.dart';
import '../models/store_product.dart';

class IAPRepository {
  static Future<List<StoreProductDTO>> getProducts({
    bool isStripe = false,
  }) async {
    var gateway = PaymentGateway.unknown;
    if (isStripe) {
      gateway = PaymentGateway.STRIPE;
    } else if (Platform.isIOS) {
      gateway = PaymentGateway.APP_STORE;
    } else if (Platform.isAndroid) {
      gateway = PaymentGateway.GOOGLE_PLAY;
    }
    return fetchProductsRequest(gateway);
  }

  static Future<PurchaseUpdateResponse> updatePurchase(PurchaseUpdateRequest purchaseUpdateRequest) async {
    return PurchaseUpdateResponse(
      state: PurchaseStatus.purchased,
    );
    // return await updatePurchaseReq(
    //   purchaseUpdateRequest,
    // );
  }

  static Future<void> grantUserSubscriptionAccess() async {
    try {
      // return await grantSubscriptionAccess();
    } catch (e) {
      logger.e('Error granting user access to subscription : $e', error: e);
      return null;
    }
  }
}
