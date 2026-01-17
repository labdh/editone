import 'package:core/models/store_product.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../enums/store_product_enum.dart';

enum ProductType {
  consumable,
  nonConsumable,
  subscription,
  unknown;

  @override
  String toString() => name;

  String get name {
    switch (this) {
      case ProductType.consumable:
        return 'CONSUMABLE';
      case ProductType.nonConsumable:
        return 'NON_CONSUMABLE';
      case ProductType.subscription:
        return 'SUBSCRIPTION';
      default:
        return 'CONSUMABLE';
    }
  }

  static ProductType? fromString(String? value) {
    switch (value) {
      case 'CONSUMABLE':
        return ProductType.consumable;
      case 'NON_CONSUMABLE':
        return ProductType.nonConsumable;
      case 'SUBSCRIPTION':
        return ProductType.subscription;
      default:
        return null;
    }
  }
}

//Join of StoreProductDTO (From dashtoon server) and ProductDetails (From payment platform)
class Product {
  String id;
  int coins;
  ProductType productType;
  String title;
  String description;
  String price; //Formatted price
  ProductDetails? productDetails;
  StoreProductDTO storeProductDTO;

  Product({
    required this.id,
    required this.coins,
    required this.productType,
    required this.title,
    required this.description,
    required this.price,
    required this.productDetails,
    required this.storeProductDTO,
  });

  int get totalCoins {
    return coins + (storeProductDTO.metadata?.bonus ?? 0);
  }

  @override
  String toString() {
    return 'Product{coins: $coins, title: $title, price: $price, productDetails: $productDetails, storeProductDTO: $storeProductDTO}';
  }
}

class PurchaseUpdateRequest {
  String userId;
  String productId;
  String token;
  String source;
  double? rawPrice;
  String? currencyCode;
  ProductType? storeProductType;
  IAPPurchaseRequestSource requestSource = IAPPurchaseRequestSource.app;
  String? currentBookShowId;

  PurchaseUpdateRequest({
    required this.userId,
    required this.productId,
    required this.token,
    required this.source,
    required this.rawPrice,
    required this.currencyCode,
    required this.storeProductType,
    this.currentBookShowId,
  });

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'productId': productId,
      'token': token,
      'source': source,
      'rawPrice': rawPrice,
      'currencyCode': currencyCode,
      'storeProductType': storeProductType?.name,
      'requestSource': IAPPurchaseRequestSource.app.name,
      'currentBookShowId': currentBookShowId
    };
  }

  static PurchaseUpdateRequest fromJson(Map<String, dynamic> json) {
    return PurchaseUpdateRequest(
      userId: json['userId'].toString(),
      productId: json['productId'].toString(),
      token: json['token'].toString(),
      source: json['source'].toString(),
      rawPrice: json['rawPrice'] as double,
      currencyCode: json['currencyCode'].toString(),
      storeProductType: ProductType.fromString(json['storeProductType'].toString()) ?? ProductType.consumable,
      currentBookShowId: json['currentBookShowId'].toString(),
    );
  }
}

PurchaseStatus purchaseStatusFromString(String value) {
  switch (value) {
    case 'PURCHASED':
      return PurchaseStatus.purchased;
    case 'PENDING':
      return PurchaseStatus.pending;
    case 'CANCELLED':
      return PurchaseStatus.canceled;
    case 'UNKNOWN':
      return PurchaseStatus.pending;
    case 'INVALID':
      return PurchaseStatus.error;
    default:
      return PurchaseStatus.error;
  }
}

class PurchaseUpdateResponse {
  PurchaseStatus state;

  PurchaseUpdateResponse({required this.state});

  PurchaseUpdateResponse.fromJson(Map<String, dynamic> json)
      : state = purchaseStatusFromString(json['state'].toString());
}

enum SubscriptionStatus {
  active,
  expired,
  cancelled,
  onHold,
  trial,
  unknown;

  static SubscriptionStatus fromString(String value) {
    switch (value) {
      case 'ACTIVE':
        return SubscriptionStatus.active;
      case 'EXPIRED':
        return SubscriptionStatus.expired;
      case 'CANCELLED':
        return SubscriptionStatus.cancelled;
      case 'ON_HOLD':
        return SubscriptionStatus.onHold;
      case 'TRIAL':
        return SubscriptionStatus.trial;
      default:
        return SubscriptionStatus.unknown;
    }
  }

  String get name {
    switch (this) {
      case SubscriptionStatus.active:
        return 'ACTIVE';
      case SubscriptionStatus.expired:
        return 'EXPIRED';
      case SubscriptionStatus.cancelled:
        return 'CANCELLED';
      case SubscriptionStatus.onHold:
        return 'ON HOLD';
      case SubscriptionStatus.trial:
        return 'TRIAL';
      default:
        return 'INACTIVE';
    }
  }
}
