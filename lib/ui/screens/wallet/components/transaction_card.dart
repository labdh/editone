import 'package:component_library/component_library.dart';
import 'package:core/enums/wallet_enum.dart';
import 'package:core/models/wallet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

class TransactionCard extends StatelessWidget {
  final WalletTransaction transaction;

  const TransactionCard({super.key, required this.transaction});

  String getTitle() {
    if (transaction.transactionType == TransactionType.debit) {
      return 'Unlock ${transaction.entityName}';
    }

    if (transaction.transactionType == TransactionType.credit) {
      if (transaction.state == TransactionState.completed) {
        return 'Purchased ${transaction.amount} coins';
      } else if (transaction.state == TransactionState.pending) {
        return 'Processing ${transaction.amount} coins';
      }
      return 'Payment Failed';
    }

    return '';
  }

  String getAsset() {
    if (transaction.transactionType == TransactionType.credit) {
      switch (transaction.state) {
        case TransactionState.completed:
          return 'assets/svg/wallet/dashcash_credited.svg';
        case TransactionState.pending:
          return 'assets/svg/wallet/pending_icon.svg';
        case TransactionState.failed:
          return 'assets/svg/wallet/failed_icon.svg';
        default:
          return 'assets/svg/wallet/dashcash_credited.svg';
      }
    } else {
      return 'assets/svg/wallet/dashcash_debited.svg';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.m,
            horizontal: AppSpacing.m,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SvgPicture.asset(
                getAsset(),
                height: 36,
                width: 36,
              ),
              SizedBox(width: AppSpacing.m),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    getTitle(),
                    style: AppText.body2.copyWith(height: 1),
                  ),
                  Text(
                    DateFormat('dd MMM yy | h:mm a').format(transaction.createdAt),
                    style: AppText.body3.copyWith(
                      color: AppColor.gray2,
                    ),
                  ),
                ],
              ),
              Spacer(),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  (transaction.transactionType == TransactionType.credit ? '+' : '-') +
                      transaction.amount.toString() +
                      " Coins",
                  style: AppText.heading3.copyWith(height: 1),
                ),
              ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.m,
          ),
          child: Divider(
            thickness: 1,
            color: AppColor.baseGray,
          ),
        ),
      ],
    );
  }
}
