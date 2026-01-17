part of 'iap_bloc.dart';

@immutable
abstract class IAPState extends Equatable {}

@immutable
class IAPInitialState extends IAPState {
  @override
  List<Object?> get props => [];
}

class IAPErrorState extends IAPState {
  @override
  List<Object?> get props => [];
}

class IAPUnavailableState extends IAPState {
  @override
  List<Object?> get props => [];
}

enum IAPPurchaseState {
  ready,
  initiated,
  verifying,
  pending,
  error,
  cancelled,
  completed;

  static IAPPurchaseState fromPurchaseStatus(PurchaseStatus status) {
    switch (status) {
      case PurchaseStatus.pending:
        return IAPPurchaseState.pending;
      case PurchaseStatus.purchased:
        return IAPPurchaseState.completed;
      case PurchaseStatus.error:
        return IAPPurchaseState.error;
      case PurchaseStatus.canceled:
        return IAPPurchaseState.cancelled;
      default:
        return IAPPurchaseState.ready;
    }
  }
}

@immutable
class IAPAvailableState extends IAPState {
  final List<Product> products;
  final Product? currentProduct;
  final IAPPurchaseState currentPurchaseState;
  final String? error;
  final String? currentBookShowId;
  final Reel? currentReel;
  final Show? currentShow;
  final bool? isSeasonPurchase;

  IAPAvailableState({
    required this.products,
    required this.currentPurchaseState,
    this.currentProduct,
    this.error,
    this.currentBookShowId,
    this.currentReel,
    this.currentShow,
    this.isSeasonPurchase,
  });

  IAPAvailableState copyWith({
    List<Product>? products,
    Product? currentProduct,
    IAPPurchaseState? currentPurchaseState,
    String? error,
    String? currentBookShowId,
    Reel? currentReel,
    Show? currentShow,
    bool? isSeasonPurchase,
  }) {
    return IAPAvailableState(
      products: products ?? this.products,
      currentPurchaseState: currentPurchaseState ?? this.currentPurchaseState,
      currentProduct: currentProduct ?? this.currentProduct,
      error: error ?? this.error,
      currentBookShowId: currentBookShowId ?? this.currentBookShowId,
      currentReel: currentReel,
      currentShow: currentShow,
      isSeasonPurchase: isSeasonPurchase,
    );
  }

  @override
  String toString() {
    return 'IAPAvailableState(products: ${products.length}, currentProduct: $currentProduct, currentPurchaseState: $currentPurchaseState, error: $error currentEpisode: $currentReel currentShow: $currentShow isSeasonPurchase: $isSeasonPurchase)';
  }

  @override
  List<Object?> get props => [
        products,
        currentPurchaseState,
        currentProduct,
        error,
        currentBookShowId,
        currentReel,
        currentShow,
        isSeasonPurchase
      ];
}
