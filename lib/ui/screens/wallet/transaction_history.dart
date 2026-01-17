import 'dart:async';

import 'package:analytics/analytics.dart';
import 'package:component_library/component_library.dart';
import 'package:core/models/base_enum.dart';
import 'package:core/models/wallet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:reels/ui/base/base_page.dart';

import '../../../bloc/iap_bloc/iap_bloc.dart';
import '../../../bloc/wallet_bloc/wallet_bloc.dart';
import '../../../models/enums/positions.dart';
import 'components/transaction_card.dart';

class TransactionHistory extends BasePage {
  const TransactionHistory({super.key});

  @override
  State<TransactionHistory> createState() => _TransactionHistoryState();
}

class _TransactionHistoryState extends BaseState<TransactionHistory> with BasicPage {
  @override
  void initState() {
    super.initState();

    WalletBloc walletBloc = BlocProvider.of<WalletBloc>(context);
    if (walletBloc.state is WalletErrorState ||
        (walletBloc.state is WalletLoadedState && (walletBloc.state as WalletLoadedState).transactions == null)) {
      walletBloc.add(WalletLoadEvent());
    }
  }

  @override
  Widget pageBody() {
    return BlocBuilder<WalletBloc, WalletState>(
      builder: (context, state) {
        List<WalletTransaction> transactions = [];
        debugPrint(state.toString());
        if (state is WalletLoadedState) {
          transactions = state.transactions ?? [];
        }
        return Scaffold(
          appBar: AppBar(
            surfaceTintColor: AppColor.baseBlack,
            backgroundColor: AppColor.baseBlack,
            leadingWidth: 250,
            leading: DashTouchable(
              name: AnalyticsEvent.back,
              onTap: () {
                context.pop();
              },
              child: Padding(
                padding: const EdgeInsets.only(left: AppSpacing.m),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SvgPicture.asset('assets/svg/back_angle.svg'),
                    const SizedBox(
                      width: AppSpacing.m,
                    ),
                    Text(
                      'Transaction History',
                      style: AppText.body1,
                    ),
                  ],
                ),
              ),
            ),
          ),
          body: RefreshIndicator(
            color: Theme.of(context).indicatorColor,
            onRefresh: () async {
              Completer completer = Completer();
              BlocProvider.of<WalletBloc>(context).add(WalletLoadEvent());
              BlocProvider.of<IAPBloc>(context).add(IAPRefreshEvent());
              BlocProvider.of<IAPBloc>(context).add(IAPRestorePurchasesEvent());

              final f1 = BlocProvider.of<WalletBloc>(context).awaitWalletLoad();

              Future.wait([f1]).then((value) => completer.complete());
              return completer.future;
            },
            child: Container(
              color: AppColor.baseBlack,
              height: MediaQuery.sizeOf(context).height,
              padding: const EdgeInsets.only(top: AppSpacing.s),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: transactions.isNotEmpty
                    ? Column(
                        children: List.generate(
                            transactions.length, (index) => TransactionCard(transaction: transactions[index])),
                      )
                    : SizedBox(
                        height: MediaQuery.sizeOf(context).height * 0.8,
                        child: Center(
                          child: Text(
                            "Looks like there's no transaction activity yet",
                            style: AppText.body2,
                          ),
                        ),
                      ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  BaseEnum screenName() {
    return Position.transactionHistoryScreen;
  }
}
