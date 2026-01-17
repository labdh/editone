import 'dart:developer';
import 'dart:io';

import 'package:analytics/analytics.dart';
import 'package:analytics/services/analytics_service.dart';
import 'package:analytics/services/appsflyer_service.dart';
import 'package:bloc/bloc.dart';
import 'package:core/constants/app_variable.dart';
import 'package:core/logger.dart';
import 'package:core/models/models.dart';
import 'package:core/repositories/iap_repository.dart';
import 'package:core/services/shared_preference_service.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_flavor/flutter_flavor.dart';
import 'package:get_it/get_it.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:reels/utils/subscription_utils.dart';

part 'subscription_state.dart';

class SubscriptionCubit extends Cubit<SubscriptionState> {
  SubscriptionCubit() : super(SubscriptionState(products: List.empty()));

  bool initializedOnce = false;
  final sp = GetIt.instance.get<SharedPreferenceService>();

  Future<void> _setUserProfile() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    Purchases.setDisplayName(user.displayName ?? 'Anonymous');

    if (user.email != null) {
      Purchases.setEmail(user.email!);
    }

    if (user.phoneNumber != null) {
      Purchases.setPhoneNumber(user.phoneNumber!);
    }

    Purchases.setMixpanelDistinctID(user.uid);
  }

  Future<void> _setAppsFlyerProperties() async {
    final appsflyerUserId = await AppsFlyerService.instance?.getAppsFlyerUID();
    if (appsflyerUserId != null) {
      await Purchases.setAppsflyerID(appsflyerUserId);
    }
  }

  Future<void> _setFacebookAnonymousId() async {
    if (Platform.isIOS) {
      Purchases.setFBAnonymousID(await AnalyticsService().getFacebookAnonymousId() ?? '');
    }
  }

  Future<void> init() async {
    if (await Purchases.isConfigured) {
      final newUser = FirebaseAuth.instance.currentUser?.uid;
      final currentUser = await Purchases.appUserID;
      if (newUser != null && currentUser != newUser) {
        await Purchases.logIn(newUser);
        _setUserProfile();
        _setAppsFlyerProperties();
      }
    } else {
      PurchasesConfiguration configuration;
      if (Platform.isAndroid) {
        configuration = PurchasesConfiguration(
          FlavorConfig.instance.variables[AppVariable.androidRevenueCatAPIKey.name] as String,
        );
      } else if (Platform.isIOS) {
        configuration = PurchasesConfiguration(
          FlavorConfig.instance.variables[AppVariable.iosRevenueCatAPIKey.name] as String,
        );
      } else {
        throw Exception('Unexpected platform : ${Platform.operatingSystem}');
      }

      await Purchases.configure(configuration);
      _setUserProfile();
      _setAppsFlyerProperties();
    }

    Purchases.setLogLevel(kDebugMode ? LogLevel.debug : LogLevel.error);

    if (!initializedOnce) {
      initializedOnce = true;
      Purchases.collectDeviceIdentifiers();
      Purchases.addCustomerInfoUpdateListener((customerInfo) {
        emit(state.copyWith(customerInfo: customerInfo));
      });
      _setFacebookAnonymousId();
    }

    load();
  }

  Future<List<StoreProduct>> _getProducts() async {
    final whitelist = (await IAPRepository.getProducts())
        .where((e) => e.productType == ProductType.subscription)
        .map((e) => e.storeProductId)
        .toList();

    if (whitelist.isEmpty) return List.empty();
    return (await Purchases.getProducts(whitelist)).toList();
  }

  Future<List<String>> _getProductsWithOffer(List<String> ids) async {
    if (Platform.isIOS) {
      final idsWithOffer = <String>[];
      final resp = await Purchases.checkTrialOrIntroductoryPriceEligibility(ids);
      for (var entry in resp.entries) {
        if (entry.value.status == IntroEligibilityStatus.introEligibilityStatusEligible) {
          idsWithOffer.add(entry.key);
        }
      }
      return idsWithOffer;
    } else {
      return ids;
    }
  }

  Future<void> load({bool invalidateCache = false}) async {
    if (!initializedOnce) return;

    if (invalidateCache) {
      await Purchases.invalidateCustomerInfoCache();
    }

    try {
      final productsFuture = _getProducts();
      final customerInfoFuture = Purchases.getCustomerInfo();

      final products = await productsFuture;
      final productsWithOffersFuture = _getProductsWithOffer(products.map((e) => e.identifier).toList());

      emit(SubscriptionState(
        products: products,
        customerInfo: await customerInfoFuture,
        productsWithOffers: await productsWithOffersFuture,
      ));
    } catch (error, stackTrace) {
      log(
        'Caught an exception during subscription cubit load',
        error: error,
        stackTrace: stackTrace,
      );
      emit(state.copyWith(isError: true, isProcessing: false));
    }
  }

  Future<void> purchase(
    StoreProduct product, {
    Function? onSuccess,
    Function? onFailure,
  }) async {
    try {
      emit(state.copyWith(
        isProcessing: true,
        subscriptionPurchaseState: SubscriptionPurchaseState.initiated,
      ));
      AnalyticsService.instance?.sendEvent(AnalyticsEvent.paymentInitiate, {
        AnalyticsTrackingProperties.productId.name: product.identifier,
        AnalyticsTrackingProperties.productPrice.name: product.price.toString(),
        AnalyticsTrackingProperties.productCurrency.name: product.currencyCode
      });

      final customerInfo = await Purchases.purchaseStoreProduct(product);

      if (customerInfo.isActive) {
        await IAPRepository.grantUserSubscriptionAccess();
        //TODO: Fix this hack
        await Future.delayed(const Duration(seconds: 1), () {});
      }

      if (onSuccess != null) {
        onSuccess();
      }

      emit(state.copyWith(
        customerInfo: customerInfo,
        isProcessing: false,
        subscriptionPurchaseState: SubscriptionPurchaseState.purchased,
      ));
    } on PlatformException catch (error, stackTrace) {
      log(
        'Caught platform exception while purchasing',
        error: error,
        stackTrace: stackTrace,
      );
      var errorCode = PurchasesErrorHelper.getErrorCode(error);
      if (errorCode == PurchasesErrorCode.purchaseCancelledError) {
        emit(state.copyWith(
          isProcessing: false,
          subscriptionPurchaseState: SubscriptionPurchaseState.cancelled,
        ));
      } else {
        AnalyticsService.instance?.sendEvent(
          AnalyticsEvent.paymentError,
          {
            AnalyticsProductProperties.errorCode.name: errorCode.name,
          },
        );
        emit(state.copyWith(
          isProcessing: false,
          subscriptionPurchaseState: SubscriptionPurchaseState.failed,
        ));
      }
      if (onFailure != null) {
        onFailure();
      }
    }
  }

  Future<void> logOut() async {
    if (await Purchases.isConfigured && await Purchases.isAnonymous) {
      try {
        await Purchases.logOut();
      } catch (error, stackTrace) {
        log(
          'Caught exception while logging out',
          error: error,
          stackTrace: stackTrace,
        );
        logger.e('Error logging out revenue cat: $error');
      }
    }
  }

  void incrementAdEpisodesWatched() {
    emit(state.copyWith(adEpisodesWatched: state.adEpisodesWatched + 1));
  }
}
