import 'package:core/models/entity.dart';

import '../enums/wallet_enum.dart';

class Wallet {
  String userId;
  int balance;

  Wallet({
    required this.userId,
    required this.balance,
  });

  Wallet.fromJson(Map<String, dynamic> json)
      : userId = json['userId'] as String,
        balance = json['balance'] as int;
}

class WalletTransaction {
  final String id;
  final String walletId;
  final String transactionId;
  final int amount;
  final TransactionType transactionType;
  final TransactionState state;
  final String? entityName;
  final EntityType entityType;
  final DateTime createdAt;
  final DateTime updatedAt;

  WalletTransaction({
    required this.id,
    required this.walletId,
    required this.transactionId,
    required this.amount,
    required this.transactionType,
    required this.state,
    required this.createdAt,
    required this.updatedAt,
    required this.entityType,
    required this.entityName,
  });

  factory WalletTransaction.fromJson(Map<String, dynamic> json) {
    return WalletTransaction(
      id: json['id'] as String,
      walletId: json['walletId'] as String,
      amount: json['amount'] as int,
      transactionId: json['transactionId'] as String,
      transactionType: TransactionType.fromString(json['transactionType'] as String),
      state: TransactionState.fromString(json['state'] as String),
      createdAt: DateTime.fromMillisecondsSinceEpoch(json["createdAt"] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(json["updatedAt"] as int),
      entityName: json['entityName'] as String?,
      entityType: EntityType.fromString(json['entityType'] as String),
    );
  }

  @override
  String toString() {
    return 'WalletTransactions(id: $id, walletId: $walletId, transactionId: $transactionId, amount: $amount, '
        'transactionType: $transactionType, state: $state, unlockedShowId: $entityName, createdAt: $createdAt, updatedAt: $updatedAt)';
  }
}
