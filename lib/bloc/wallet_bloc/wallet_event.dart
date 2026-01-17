part of 'wallet_bloc.dart';

@immutable
abstract class WalletEvent extends Equatable {
  @override
  List<Object> get props => [];
}

@immutable
class WalletLoadEvent extends WalletEvent {
  final bool sendEvent;

  WalletLoadEvent({this.sendEvent = false});
}

@immutable
class WalletResetEvent extends WalletEvent {
  WalletResetEvent();
}
