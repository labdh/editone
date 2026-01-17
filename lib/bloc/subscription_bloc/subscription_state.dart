part of 'subscription_cubit.dart';

enum SubscriptionPurchaseState {
  initiated,
  purchased,
  cancelled,
  failed;
}

@immutable
class SubscriptionState extends Equatable {
  const SubscriptionState({
    this.isError = false,
    this.isProcessing = false,
    this.adEpisodesWatched = 0,
    this.customerInfo,
    this.products = const [],
    this.productsWithOffers = const [],
    this.subscriptionPurchaseState,
  });

  final bool isError;
  final bool isProcessing;
  final int adEpisodesWatched;
  final CustomerInfo? customerInfo;
  final List<StoreProduct> products;
  final List<String> productsWithOffers;
  final SubscriptionPurchaseState? subscriptionPurchaseState;

  SubscriptionState copyWith(
          {bool? isError,
          bool? isProcessing,
          int? adEpisodesWatched,
          CustomerInfo? customerInfo,
          List<StoreProduct>? products,
          List<String>? productsWithOffers,
          SubscriptionPurchaseState? subscriptionPurchaseState}) =>
      SubscriptionState(
          isError: isError ?? this.isError,
          isProcessing: isProcessing ?? this.isProcessing,
          adEpisodesWatched: adEpisodesWatched ?? this.adEpisodesWatched,
          customerInfo: customerInfo ?? this.customerInfo,
          products: products ?? this.products,
          productsWithOffers: productsWithOffers ?? this.productsWithOffers,
          subscriptionPurchaseState: subscriptionPurchaseState);

  @override
  // TODO: implement props
  List<Object?> get props => [
        isError,
        isProcessing,
        adEpisodesWatched,
        customerInfo,
        products,
        productsWithOffers,
        subscriptionPurchaseState,
      ];
}
