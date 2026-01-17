part of 'iap_bloc.dart';

@immutable
abstract class IAPEvent extends Equatable {}

@immutable
class IAPRefreshEvent extends IAPEvent {
  @override
  List<Object?> get props => [];
}

@immutable
class IAPPurchaseInitiatedEvent extends IAPEvent {
  final Product product;
  final Reel? currentReel;
  final Show? currentShow;

  IAPPurchaseInitiatedEvent(
    this.product, {
    this.currentReel,
    this.currentShow,
  });

  @override
  List<Object?> get props => [
        product,
        currentReel,
        currentShow,
      ];
}

@immutable
class IAPPurchaseUpdateEvent extends IAPEvent {
  final IAPPurchaseState purchaseState;
  final Product? product;
  final String? error;
  final Reel? currentReel;
  final Show? currentShow;
  final bool? isSeasonPurchase;

  IAPPurchaseUpdateEvent(
    this.purchaseState, {
    this.product,
    this.error,
    this.currentReel,
    this.currentShow,
    this.isSeasonPurchase,
  });

  @override
  List<Object?> get props => [purchaseState, error, product, currentReel, currentShow, isSeasonPurchase];
}

@immutable
class IAPResetEvent extends IAPEvent {
  @override
  List<Object?> get props => [];
}

@immutable
class IAPRestorePurchasesEvent extends IAPEvent {
  @override
  List<Object?> get props => [];
}
