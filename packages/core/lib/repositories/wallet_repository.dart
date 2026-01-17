import 'dart:async';

import 'package:core/enums/wallet_enum.dart';
import 'package:core/models/entity.dart';
import 'package:core/models/wallet.dart';

class WalletRepository {
  Future<Wallet> getWalletBalance() async {
    return Wallet(
      balance: 1000,
      userId: '',
    );
  }

  Future<List<WalletTransaction>> fetchUserWalletTransactions(List<String> transactionTypes) async {
    return [
      WalletTransaction(
        amount: 100,
        transactionType: TransactionType.credit,
        state: TransactionState.completed,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        transactionId: '1',
        id: '1',
        walletId: '1',
        entityType: EntityType.dashcash,
        entityName: null,
      ),
      WalletTransaction(
        amount: 6,
        transactionType: TransactionType.debit,
        state: TransactionState.completed,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        transactionId: '1',
        id: '1',
        walletId: '1',
        entityType: EntityType.show,
        entityName: 'TOB',
      ),
      WalletTransaction(
        amount: 6,
        transactionType: TransactionType.debit,
        state: TransactionState.completed,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        transactionId: '1',
        id: '1',
        walletId: '1',
        entityType: EntityType.show,
        entityName: 'TOB',
      ),
      WalletTransaction(
        amount: 6,
        transactionType: TransactionType.debit,
        state: TransactionState.failed,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        transactionId: '1',
        id: '1',
        walletId: '1',
        entityType: EntityType.show,
        entityName: 'TOB',
      ),
    ];
  }
}
