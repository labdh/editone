part of 'wallet_bloc.dart';

@immutable
abstract class WalletState extends Equatable {}

@immutable
class WalletInitialState extends WalletState {
  WalletInitialState();

  @override
  List<Object?> get props => [];
}

@immutable
class WalletLoadedState extends WalletState {
  final int balance;
  final List<WalletTransaction>? transactions;

  WalletLoadedState({required this.balance, required this.transactions});

  WalletLoadedState copyWith({
    int? coins,
    List<WalletTransaction>? transactions,
    bool? statusSent,
  }) {
    return WalletLoadedState(
      balance: coins ?? this.balance,
      transactions: transactions ?? this.transactions,
    );
  }

  @override
  List<Object?> get props => [balance, transactions];

  @override
  String toString() {
    return 'WalletLoadedState(coins: $balance, transactions length: ${transactions?.length})';
  }
}

@immutable
class WalletLoadingState extends WalletState {
  final bool statusSent;

  WalletLoadingState({required this.statusSent});

  WalletLoadingState copyWith({int? coins, List<WalletTransaction>? transactions, bool? statusSent}) {
    return WalletLoadingState(
      statusSent: statusSent ?? this.statusSent,
    );
  }

  @override
  List<Object?> get props => [statusSent];

  @override
  String toString() {
    return 'WalletLoadingState(statusSent: $statusSent)';
  }
}

@immutable
class WalletErrorState extends WalletState {
  final DashExceptionType dashExceptionType;

  WalletErrorState({required this.dashExceptionType});

  @override
  List<Object?> get props => [dashExceptionType];
}
