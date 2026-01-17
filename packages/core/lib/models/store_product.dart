import 'package:core/models/product.dart';

import '../enums/store_product_enum.dart';

class StoreProductDTO {
  final String id;
  final String name;
  final String description;
  final int price;
  final StoreProductUnit unit;
  final int quantity;
  final ProductType productType;
  final PaymentGateway gateway;
  final String storeProductId;
  StoreProductMetadata? metadata;

  StoreProductDTO({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.unit,
    required this.quantity,
    required this.productType,
    required this.gateway,
    required this.storeProductId,
    this.metadata,
  });

  factory StoreProductDTO.fromJson(Map<String, dynamic> json) {
    return StoreProductDTO(
      id: json['id'].toString(),
      name: json['name'].toString(),
      description: json['description'].toString(),
      price: json['price'] as int,
      unit: _parseStoreProductUnit(json['unit'].toString()),
      quantity: json['quantity'] as int,
      productType: _parseProductType(json['productType'].toString()),
      gateway: _parsePaymentGateway(json['gateway'].toString()),
      storeProductId: json['storeProductId'].toString(),
      metadata:
          json['metadata'] != null ? StoreProductMetadata.fromJson(json['metadata'] as Map<String, dynamic>) : null,
    );
  }

  static StoreProductUnit _parseStoreProductUnit(String value) {
    switch (value) {
      case 'COIN':
        return StoreProductUnit.COIN;
      case 'PASS':
        return StoreProductUnit.PASS;
      case 'BOOK':
        return StoreProductUnit.BOOK;
      default:
        return StoreProductUnit.unknown;
    }
  }

  static ProductType _parseProductType(String value) {
    switch (value) {
      case 'CONSUMABLE':
        return ProductType.consumable;
      case 'NON_CONSUMABLE':
        return ProductType.nonConsumable;
      case 'SUBSCRIPTION':
        return ProductType.subscription;
      default:
        return ProductType.unknown;
    }
  }

  static PaymentGateway _parsePaymentGateway(String value) {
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

  @override
  String toString() {
    return 'StoreProductDTO(id: $id, name: $name, description: $description, price: $price, unit: $unit, '
        'quantity: $quantity, productType: $productType, gateway: $gateway, storeProductId: $storeProductId, '
        'metadata: $metadata)';
  }
}

class StoreProductMetadata {
  final int bonus;
  final int? expirationDuration;
  final StoreProductSubType? subType;
  final int? remainingPacks;
  final int? packPurchases;
  final int? trialDays;
  final String? hint;

  StoreProductMetadata({
    required this.bonus,
    this.expirationDuration,
    this.subType,
    this.remainingPacks,
    this.packPurchases,
    this.trialDays,
    this.hint,
  });

  static StoreProductMetadata fromJson(Map<String, dynamic> json) {
    return StoreProductMetadata(
      bonus: json['bonus'] as int,
      expirationDuration: json['expirationDuration'] as int,
      subType: _parseSubType(json['subType'].toString()),
      remainingPacks: json['remainingPacks'] as int,
      packPurchases: json['packPurchases'] as int,
      trialDays: json['trialDays'] as int,
      hint: json['hint'] as String?,
    );
  }

  static StoreProductSubType? _parseSubType(String? value) {
    switch (value) {
      case 'STARTER_PACK':
        return StoreProductSubType.starterPack;
      case 'CHRISTMAS_PACK':
        return StoreProductSubType.christmasPack;
      case 'BEST_VALUE_PACK':
        return StoreProductSubType.bestValuePack;
      case 'PROMOTION_PACK':
        return StoreProductSubType.promotionPack;
      case 'SAVER_PACK':
        return StoreProductSubType.saverPack;
      case 'LIFETIME_PACK':
        return StoreProductSubType.lifeTimePack;
      case 'LIMITED_SUPPLY':
        return StoreProductSubType.limitedSupply;
      case 'MOST_POPULAR_PACK':
        return StoreProductSubType.mostPopularPack;
      case 'UPSELL_PACK':
        return StoreProductSubType.upsellPack;
      default:
        return null;
    }
  }

  @override
  String toString() {
    return 'StoreProductMetadata(bonus: $bonus, '
        'expirationDuration: $expirationDuration, subType: $subType)';
  }
}

enum StoreProductSubType {
  starterPack,
  christmasPack,
  bestValuePack,
  promotionPack,
  saverPack,
  lifeTimePack,
  limitedSupply,
  mostPopularPack,
  upsellPack,
}
