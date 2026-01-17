import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:analytics/analytics.dart';
import 'package:analytics/enums/analytics_enum.dart';
import 'package:analytics/services/analytics_service.dart';
import 'package:bloc/bloc.dart';
import 'package:collection/collection.dart';
import 'package:component_library/components/snackbar.dart';
import 'package:core/logger.dart';
import 'package:core/models/product.dart';
import 'package:core/models/reel.dart';
import 'package:core/models/show.dart';
import 'package:core/models/store_product.dart';
import 'package:core/repositories/iap_repository.dart';
import 'package:core/services/shared_preference_service.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:reels/utils/iap_utils.dart';

part 'iap_event.dart';
part 'iap_state.dart';

class IAPBloc extends Bloc<IAPEvent, IAPState> {
  late final InAppPurchase iapConnection;
  late final StreamSubscription<List<PurchaseDetails>> _purchaseStream;

  IAPBloc() : super(IAPInitialState()) {
    on<IAPRefreshEvent>(_onIAPRefreshEvent);
    on<IAPPurchaseInitiatedEvent>(_onIAPPurchaseInitiateEvent);
    on<IAPPurchaseUpdateEvent>(_onIAPPurchaseUpdateEvent);
    on<IAPResetEvent>(_onIAPResetEvent);
    on<IAPRestorePurchasesEvent>(_onRestorePurchaseEvent);

    iapConnection = InAppPurchase.instance;
    _purchaseStream = iapConnection.purchaseStream.listen(_onPurchaseUpdate);
    add(IAPRefreshEvent());
  }

  Future<void> _onIAPRefreshEvent(IAPRefreshEvent event, Emitter<IAPState> emit) async {
    final currState = state;
    if (currState is IAPAvailableState && (currState.currentPurchaseState == IAPPurchaseState.verifying)) return;
    final bool isAvailable = await iapConnection.isAvailable();
    if (!isAvailable) {
      emit(IAPUnavailableState());
      return;
    }

    List<StoreProductDTO> storeProducts = [];
    try {
      //Get list of products from dashtoon server
      storeProducts = await IAPRepository.getProducts();
      //.where((e) => e.productType != ProductType.subscription).toList();
    } catch (e) {
      logger.e(e);
      emit(IAPErrorState());
      return;
    }

    List<Product> products = [];

    //Get list of products available for the user
    final filteredProducts =
        (await iapConnection.queryProductDetails(storeProducts.map((e) => e.storeProductId).toSet()))
            .productDetails
            .where((element) => element.rawPrice > 0);

    if (filteredProducts.isEmpty) {
      emit(IAPUnavailableState());
    }

    //Join the list of product from dashtoon server with the list of products from payment platform
    final validProducts =
        storeProducts.map((e) => e.storeProductId).toSet().intersection(filteredProducts.map((e) => e.id).toSet());

    products = validProducts.map((e) {
      final storeProduct = storeProducts.firstWhere((element) => element.storeProductId == e);
      final allProductDetails = filteredProducts.where((element) => element.id == e);
      var productDetails = allProductDetails.sortedBy<num>((element) => element.rawPrice).last;

      return Product(
        id: e,
        coins: storeProduct.quantity,
        productType: storeProduct.productType,
        title: storeProduct.name,
        description: storeProduct.description,
        price: productDetails.price,
        productDetails: productDetails,
        storeProductDTO: storeProduct,
      );
    }).toList();

    emit(state is IAPAvailableState
        ? (state as IAPAvailableState).copyWith(
            products: products,
            currentPurchaseState: IAPPurchaseState.ready,
            currentProduct: null,
          )
        : IAPAvailableState(
            products: products,
            currentPurchaseState: IAPPurchaseState.ready,
            currentProduct: null,
          ));
  }

  void _onIAPPurchaseInitiateEvent(IAPPurchaseInitiatedEvent iapPurchaseInitiateEvent, Emitter<IAPState> emit) async {
    if (state is! IAPAvailableState) return;
    if (iapPurchaseInitiateEvent.product.productType == ProductType.subscription) {
      showDashSnackBar(
        message: 'Subscription is not available',
      );
      return;
    }

    if ((state as IAPAvailableState)
            .products
            .firstWhereOrNull((element) => element.id == iapPurchaseInitiateEvent.product.id) ==
        null) {
      showDashSnackBar(
        message: 'The product is no longer available',
      );
      return;
    }

    emit((state as IAPAvailableState).copyWith(
      currentPurchaseState: IAPPurchaseState.initiated,
      currentProduct: iapPurchaseInitiateEvent.product,
      currentReel: iapPurchaseInitiateEvent.currentReel,
      currentShow: iapPurchaseInitiateEvent.currentShow,
    ));
    buy(iapPurchaseInitiateEvent.product);
  }

  @override
  Future<void> close() {
    _purchaseStream.cancel();
    return super.close();
  }

  Future<void> buy(Product product) async {
    switch (product.productType) {
      case ProductType.consumable:
        await iapConnection.buyConsumable(
          purchaseParam: PurchaseParam(
            productDetails: product.productDetails!,
            applicationUserName: FirebaseAuth.instance.currentUser!.uid,
          ),
          autoConsume: true,
        );
        break;
      default:
        throw ArgumentError.value(product, '${product.productType} is not supported');
    }
  }

  Future<void> _onPurchaseUpdate(List<PurchaseDetails> purchaseDetailsList) async {
    for (var purchaseDetails in purchaseDetailsList) {
      await _handlePurchase(purchaseDetails);
    }
  }

  void _onIAPPurchaseUpdateEvent(IAPPurchaseUpdateEvent updateEvent, Emitter<IAPState> emit) {
    if (state is! IAPAvailableState) return;

    emit((state as IAPAvailableState).copyWith(
        currentProduct: updateEvent.product,
        currentPurchaseState: updateEvent.purchaseState,
        error: updateEvent.error,
        currentReel: updateEvent.currentReel,
        currentShow: updateEvent.currentShow,
        isSeasonPurchase: updateEvent.isSeasonPurchase));
  }

  Future<void> _handlePurchase(PurchaseDetails purchaseDetails) async {
    logger.i(
        'Handling purchase: ${purchaseDetails.productID}, ${purchaseDetails.status}, ${purchaseDetails.purchaseID}, ${purchaseDetails.error}');
    logger.i('Token: ${purchaseDetails.verificationData.serverVerificationData}');
    logger.i('Error: ${purchaseDetails.error}');

    final product = getProductForId(purchaseDetails.productID);
    if (product?.productType == ProductType.subscription) {
      //Subscription purchases handled by subscription bloc
      return;
    }

    if (purchaseDetails.pendingCompletePurchase) {
      try {
        await iapConnection.completePurchase(purchaseDetails);
      } catch (e) {
        logger.e(e);
        AnalyticsService.instance?.sendEvent(
          AnalyticsEvent.paymentConsumeError,
          getPaymentEventData(
            purchaseDetails,
            error: IAPError(
              source: paymentGateway.name,
              code: 'manual-consume-failed',
              message: e.toString(),
            ),
          ),
        );
      }
    }

    if (Platform.isIOS && purchaseDetails.status == PurchaseStatus.pending && purchaseDetails.purchaseID == null) {
      //payment initiated, do nothing
      return;
    }

    if (purchaseDetails.status == PurchaseStatus.canceled) {
      AnalyticsService.instance?.sendEvent(
        AnalyticsEvent.paymentCancelled,
        getPaymentEventData(purchaseDetails),
      );

      add(IAPPurchaseUpdateEvent(IAPPurchaseState.cancelled));
      return;
    }

    //Payment processing screen opens on verifying event
    if (purchaseDetails.status != PurchaseStatus.restored) {
      if (state is IAPAvailableState) {
        final availableState = state as IAPAvailableState;
        add(IAPPurchaseUpdateEvent(
          IAPPurchaseState.verifying,
          currentReel: availableState.currentReel,
          currentShow: availableState.currentShow,
          isSeasonPurchase: availableState.isSeasonPurchase,
        ));
      } else {
        add(IAPPurchaseUpdateEvent(
          IAPPurchaseState.verifying,
        ));
      }
    }

    if (purchaseDetails.status == PurchaseStatus.error) {
      AnalyticsService.instance?.sendEvent(
        AnalyticsEvent.paymentError,
        getPaymentEventData(purchaseDetails, error: purchaseDetails.error),
      );
      storePaymentError(purchaseDetails);
      add(IAPPurchaseUpdateEvent(IAPPurchaseState.fromPurchaseStatus(purchaseDetails.status),
          error: purchaseDetails.error?.toString() ?? ''));
      return;
    }

    if (purchaseDetails.status == PurchaseStatus.restored) {
      if (FirebaseAuth.instance.currentUser?.isAnonymous ?? true) {
        return;
      }

      AnalyticsService.instance?.sendEvent(
        AnalyticsEvent.paymentRestored,
        getPaymentEventData(purchaseDetails),
      );
    }

    if (!(purchaseDetails.status == PurchaseStatus.pending ||
        purchaseDetails.status == PurchaseStatus.purchased ||
        purchaseDetails.status == PurchaseStatus.restored)) {
      return;
    }

    try {
      AnalyticsService.instance?.sendEvent(
        AnalyticsEvent.gatewayPaymentComplete,
        getPaymentEventData(purchaseDetails),
      );

      String? bookShowId;
      if (state is IAPAvailableState) {
        bookShowId = (state as IAPAvailableState).currentBookShowId;
      }

      PurchaseUpdateRequest purchaseUpdateRequest = PurchaseUpdateRequest(
        userId: FirebaseAuth.instance.currentUser!.uid,
        productId: purchaseDetails.productID,
        token: purchaseDetails.verificationData.serverVerificationData,
        source: purchaseDetails.verificationData.source,
        rawPrice: product?.rawPrice,
        currencyCode: product?.currencyCode,
        storeProductType: product?.productType,
        currentBookShowId: bookShowId,
      );

      PurchaseUpdateResponse purchaseResponse = await IAPRepository.updatePurchase(purchaseUpdateRequest);

      if (purchaseDetails.status != PurchaseStatus.restored) {
        if (state is IAPAvailableState) {
          final availableState = state as IAPAvailableState;
          add(IAPPurchaseUpdateEvent(
            IAPPurchaseState.fromPurchaseStatus(purchaseResponse.state),
            error: purchaseDetails.error?.toString() ?? '',
            currentReel: availableState.currentReel,
            currentShow: availableState.currentShow,
            isSeasonPurchase: availableState.isSeasonPurchase,
          ));
        } else {
          add(IAPPurchaseUpdateEvent(
            IAPPurchaseState.fromPurchaseStatus(purchaseResponse.state),
            error: purchaseDetails.error?.toString() ?? '',
          ));
        }
      } else if (purchaseDetails.status == PurchaseStatus.restored &&
          purchaseResponse.state == PurchaseStatus.purchased) {
        add(IAPPurchaseUpdateEvent(
          IAPPurchaseState.completed,
          product: product,
        ));
      }

      final productType = product?.productType ?? ProductType.consumable;

      if (purchaseResponse.state == PurchaseStatus.purchased) {
        final parameters = getPaymentEventData(purchaseDetails);
        parameters.addAll({AnalyticsTrackingProperties.showId.name: bookShowId.toString()});

        await AnalyticsService.instance?.logPurchase(
          amount: product?.rawPrice ?? 0.0,
          productId: purchaseDetails.productID,
          currency: product?.currencyCode ?? 'USD',
          parameters: parameters,
          orderId: purchaseDetails.purchaseID ?? purchaseDetails.productID,
          productType: productType,
        );
        removeProcessedPayments(purchaseDetails.purchaseID ?? '');
      } else {
        await AnalyticsService.instance
            ?.sendEvent(eventFromPurchaseState(purchaseResponse.state), getPaymentEventData(purchaseDetails));
      }
    } catch (e) {
      //API call for server side verification failed
      logger.e(e);

      AnalyticsService.instance?.sendEvent(
        AnalyticsEvent.paymentError,
        getPaymentEventData(
          purchaseDetails,
          error: IAPError(
            source: paymentGateway.name,
            code: 'ssv-failed',
            message: 'Server Side Verification Failed:\n$e',
          ),
        ),
      );

      if (purchaseDetails.status != PurchaseStatus.restored) {
        //Show pending screen, and process later
        add(IAPPurchaseUpdateEvent(IAPPurchaseState.pending));
        storePendingPayments(purchaseDetails);
      }
    }
  }

  void _onIAPResetEvent(IAPResetEvent iapResetEvent, Emitter<IAPState> emit) {
    emit(IAPInitialState());
  }

  //Processed pending/failed payments
  Future<void> _onRestorePurchaseEvent(IAPRestorePurchasesEvent event, Emitter<IAPState> emit) async {
    final sp = GetIt.instance.get<SharedPreferenceService>();
    final isSubscriptionUser =
        (sp.getString(SharedPreferenceKey.subscriptionAB, defaultValue: 'false') ?? 'false').trim().toLowerCase() ==
            'true';

    if (!isSubscriptionUser) {
      iapConnection.restorePurchases(
        applicationUserName: FirebaseAuth.instance.currentUser?.uid,
      );
    }

    //Processes payments from whom server side verification failed
    final pendingPayments = sp.getList(SharedPreferenceKey.pendingPayments) ?? [];
    for (var pendingPayment in pendingPayments) {
      try {
        final purchaseUpdateRequest =
            PurchaseUpdateRequest.fromJson(jsonDecode(pendingPayment) as Map<String, dynamic>);

        if (purchaseUpdateRequest.userId != FirebaseAuth.instance.currentUser?.uid) {
          continue;
        }

        //create event data for events
        Map<String, dynamic> eventData = jsonDecode(pendingPayment) as Map<String, dynamic>;
        eventData.remove('token');

        eventData['currency'] = eventData['currencyCode'];
        eventData.remove('currencyCode');
        eventData['price'] = eventData['rawPrice'];
        eventData['id'] = eventData['productId'];

        final product = getProductForId(purchaseUpdateRequest.productId);
        if ((product != null && product.productType == ProductType.subscription) ||
            purchaseUpdateRequest.productId.isEmpty) {
          //Subscription purchases handled by subscription bloc
          removeProcessedPayments(
            (jsonDecode(pendingPayment) as Map<String, dynamic>)['orderId'].toString(),
          );
          return;
        }

        //send payment restored event
        AnalyticsService.instance?.sendEvent(AnalyticsEvent.paymentRestored, eventData);

        //server side verification
        PurchaseUpdateResponse purchaseResponse = await IAPRepository.updatePurchase(purchaseUpdateRequest);

        //remove from pending list
        sp.removeFromList(SharedPreferenceKey.pendingPayments, pendingPayment);

        //send event for payment state
        if (purchaseResponse.state == PurchaseStatus.purchased) {
          add(IAPPurchaseUpdateEvent(
            IAPPurchaseState.completed,
            product: product,
          ));

          await AnalyticsService.instance?.logPurchase(
            amount: product?.rawPrice ?? 0.0,
            productId: purchaseUpdateRequest.productId,
            currency: purchaseUpdateRequest.currencyCode ?? 'USD',
            parameters: eventData,
            orderId: eventData['orderId'] as String? ?? purchaseUpdateRequest.token,
            productType: product?.productType ?? ProductType.consumable,
          );
          removeProcessedPayments(jsonDecode(pendingPayment)['orderId'].toString());
        } else {
          AnalyticsService.instance?.sendEvent(eventFromPurchaseState(purchaseResponse.state), eventData);
        }
      } catch (e) {
        logger.e(e);
        //Ignore, will be processed on next restore
      }
    }
  }

  //TODO: Cleanup this logic
  Future<void> removeProcessedPayments(String orderId) async {
    final sp = GetIt.instance.get<SharedPreferenceService>();
    final payments = sp.getList(SharedPreferenceKey.paymentErrors) ?? [];
    final processedPayments = payments.where((e) => jsonDecode(e)['orderId'] == orderId);
    if (processedPayments.isNotEmpty) {
      for (var element in processedPayments) {
        sp.removeFromList(SharedPreferenceKey.paymentErrors, element);
      }
    }
  }

  Future<void> storePaymentError(PurchaseDetails purchaseDetails) async {
    final product = getProductForId(purchaseDetails.productID);
    final jsonData = {
      'userId': FirebaseAuth.instance.currentUser?.uid ?? '',
      'productId': purchaseDetails.productID,
      'orderId': purchaseDetails.purchaseID,
      'error': purchaseDetails.error?.toString(),
      'rawPrice': product?.rawPrice,
      'currencyCode': product?.currencyCode,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };
    final sp = GetIt.instance.get<SharedPreferenceService>();
    final list = (sp.getList(SharedPreferenceKey.paymentErrors) ?? []).map((e) => jsonDecode(e)).toList();
    if (list.length > 10) {
      list.sort((a, b) => (a['timestamp'] as int).compareTo(b['timestamp'] as int));
      list.removeAt(0);
    }
    list.add(jsonData);
    sp.setList(SharedPreferenceKey.paymentErrors, list.map((e) => jsonEncode(e)).toList());
  }

  //Helper methods
  Future<void> storePendingPayments(PurchaseDetails purchaseDetails) async {
    //Add purchase to pending list
    final sp = GetIt.instance.get<SharedPreferenceService>();
    final product = getProductForId(purchaseDetails.productID);
    final productDetails = product?.productDetails;

    if (purchaseDetails.verificationData.serverVerificationData.isEmpty) {
      return;
    }

    var data = PurchaseUpdateRequest(
      userId: FirebaseAuth.instance.currentUser!.uid,
      productId: purchaseDetails.productID,
      token: purchaseDetails.verificationData.serverVerificationData,
      source: purchaseDetails.verificationData.source,
      rawPrice: productDetails?.rawPrice,
      currencyCode: productDetails?.currencyCode,
      storeProductType: product?.productType,
    ).toJson();

    data['orderId'] = purchaseDetails.purchaseID;
    data['displayedPrice'] = productDetails?.price;
    data['timestamp'] = DateTime.now().millisecondsSinceEpoch;

    sp.appendList(
      SharedPreferenceKey.pendingPayments,
      jsonEncode(data),
    );
  }

  Map<String, dynamic> getPaymentEventData(PurchaseDetails purchaseDetails, {IAPError? error}) {
    var productId = purchaseDetails.productID;

    if (productId.isEmpty && state is IAPAvailableState) {
      productId = (state as IAPAvailableState).currentProduct?.id ?? '';
    }

    final product = getProductForId(productId);

    var eventData = product?.data ?? {};

    if (error != null) {
      eventData[AnalyticsProductProperties.error.name] = error;
      eventData[AnalyticsProductProperties.errorCode.name] = error.code;
      eventData[AnalyticsProductProperties.errorMessage.name] = error.message;
      eventData[AnalyticsProductProperties.errorDetails.name] = error.details;
    }
    return eventData;
  }

  Product? getProductForId(String productId) {
    return (state is IAPAvailableState)
        ? (state as IAPAvailableState).products.firstWhereOrNull((element) => element.id == productId)
        : null;
  }
}
