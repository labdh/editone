enum TransactionType {
  credit,
  debit,
  unknown;

  String get name {
    switch (this) {
      case TransactionType.credit:
        return 'CREDIT';
      case TransactionType.debit:
        return 'DEBIT';
      default:
        return '';
    }
  }

  static TransactionType fromString(String value) {
    if (value == 'CREDIT') {
      return TransactionType.credit;
    } else if (value == 'DEBIT') {
      return TransactionType.debit;
    } else {
      return unknown;
    }
  }
}

enum TransactionState {
  pending,
  completed,
  failed,
  unknown;

  static TransactionState fromString(String value) {
    if (value == 'PENDING') {
      return TransactionState.pending;
    } else if (value == 'COMPLETED') {
      return TransactionState.completed;
    } else if (value == 'FAILED') {
      return TransactionState.failed;
    } else {
      return unknown;
    }
  }
}
