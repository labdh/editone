import 'package:analytics/enums/analytics_enum.dart';
import 'package:core/models/product.dart';
import 'package:purchases_flutter/models/customer_info_wrapper.dart';
import 'package:purchases_flutter/models/entitlement_info_wrapper.dart';
import 'package:purchases_flutter/models/store_product_wrapper.dart';
import 'package:reels/utils/date_utils.dart';

extension StoreProductExtension on StoreProduct {
  bool get isTrial => introductoryPrice?.price == 0.0;

  bool get isDiscounted => introductoryPrice != null && introductoryPrice!.price > 0;

  int get discountPercentage {
    if (isDiscounted) {
      return ((1 - introductoryPrice!.price / price) * 100).toInt();
    }
    return 0;
  }

  String get actualPrice {
    final duration = parseISO(subscriptionPeriod ?? 'P0D');
    final formattedDuration = getFormattedDuration(duration);
    return '$priceString / $formattedDuration';
  }

  String get discountedPrice {
    final duration = parseISO(introductoryPrice?.period ?? 'P0D');
    final formattedDuration = getFormattedDuration(duration);
    return '${introductoryPrice?.priceString} / $formattedDuration';
  }
}

String getFormattedDuration(Duration duration, {bool isIntro = false}) {
  final days = duration.inDays;
  if (duration.inDays >= 365) {
    return days > 365
        ? '${(days / 365).floor()} years'
        : isIntro
            ? 'first year'
            : 'year';
  } else if (duration.inDays >= 30) {
    return days > 30
        ? '${(days / 30).floor()} months'
        : isIntro
            ? 'first month'
            : 'month';
  } else if (duration.inDays >= 7) {
    return days > 7
        ? '${(days / 7).floor()} weeks'
        : isIntro
            ? 'first week'
            : 'week';
  } else if (duration.inDays >= 1) {
    return days > 1
        ? '$days days'
        : isIntro
            ? 'first day'
            : 'day';
  } else if (duration.inHours > 0) {
    return duration.inHours > 1 ? '${duration.inHours} hours' : 'hour';
  } else if (duration.inMinutes > 0) {
    return duration.inMinutes > 1 ? '${duration.inMinutes} minutes' : 'minute';
  } else {
    return 'minute';
  }
}

extension CustomerInfoExtension on CustomerInfo {
  Map<String, String> get analyticsProperties => {
        AnalyticsTrackingProperties.subscriptionId.name: activeSubscriptions.firstOrNull.toString(),
        AnalyticsTrackingProperties.subscriptionStatus.name: subscriptionStatus.name,
        AnalyticsTrackingProperties.subscriptionExpiresAt.name: expiresAt.toString(),
        AnalyticsTrackingProperties.subscriptionCreatedAt.name: createdAt.toString(),
      };

  DateTime? get expiresAt {
    final entitlement = entitlements.active.values.firstOrNull;
    if (entitlement?.expirationDate != null) {
      return DateTime.parse(entitlement!.expirationDate!);
    }

    return null;
  }

  DateTime? get createdAt {
    final entitlement = entitlements.active.values.firstOrNull;
    if (entitlement?.originalPurchaseDate != null) {
      return DateTime.parse(entitlement!.originalPurchaseDate);
    }

    return null;
  }

  String? get productId {
    final entitlement = entitlements.active.values.firstOrNull;
    return entitlement?.productIdentifier;
  }

  bool get isActive {
    return entitlements.active.isNotEmpty;
  }

  bool get isTrial {
    return entitlements.active.values.firstOrNull?.periodType == PeriodType.trial;
  }

  bool get willRenew {
    final entitlement = entitlements.active.values.firstOrNull;
    return entitlement?.willRenew ?? false;
  }

  SubscriptionStatus get subscriptionStatus {
    final activeEntitlement = entitlements.active.values.firstOrNull;

    if (activeEntitlement != null) {
      if (!willRenew) {
        return SubscriptionStatus.cancelled;
      } else if (isTrial) {
        return SubscriptionStatus.trial;
      } else {
        return SubscriptionStatus.active;
      }
    }
    return SubscriptionStatus.expired;
  }

  bool get hasBillingError {
    final activeEntitlement = entitlements.active.values.firstOrNull;
    if (activeEntitlement != null) {
      if (activeEntitlement.billingIssueDetectedAt != null) {
        return true;
      }
    }

    return false;
  }
}
