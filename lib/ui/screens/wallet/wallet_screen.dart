import 'dart:async';

import 'package:analytics/analytics.dart';
import 'package:component_library/component_library.dart';
import 'package:core/exceptions/dash_exception.dart';
import 'package:core/models/base_enum.dart';
import 'package:core/models/product.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:reels/ui/screens/wallet/components/coin_array.dart';

import '../../../bloc/iap_bloc/iap_bloc.dart';
import '../../../bloc/wallet_bloc/wallet_bloc.dart';
import '../../../models/enums/positions.dart';
import '../../base/base_page.dart';
import '../../components/error_screen.dart';
import 'components/tnc_bottom_sheet.dart';
import 'dash_cash_packs.dart';

class WalletScreen extends BasePage {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends BaseState<WalletScreen> with BasicPage, SingleTickerProviderStateMixin {
  @override
  BaseEnum screenName() {
    return Position.walletScreen;
  }

  Product? selectedProduct;

  @override
  void initState() {
    super.initState();

    //Refresh wallet on screen load
    WalletBloc walletBloc = BlocProvider.of<WalletBloc>(context);
    IAPBloc iapBloc = BlocProvider.of<IAPBloc>(context);
    walletBloc.add(WalletLoadEvent());

    final IAPState iapBlocState = iapBloc.state;
    if (iapBlocState is IAPErrorState) {
      iapBloc.add(IAPRefreshEvent());
    }
  }

  @override
  Widget pageBody() {
    return BlocListener<IAPBloc, IAPState>(
      listener: (BuildContext context, IAPState state) {},
      child: SafeArea(
        bottom: false,
        top: false,
        child: Scaffold(
          extendBodyBehindAppBar: true,
          backgroundColor: AppColor.black1,
          appBar: AppBar(
            surfaceTintColor: Colors.transparent,
            shadowColor: Colors.transparent,
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: DashBackButton(
              onTap: () {
                context.pop();
              },
            ),
            actions: [
              DashTouchable(
                name: AnalyticsEvent.walletHistory,
                onTap: () {
                  context.pushNamed('history');
                },
                child: Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.m),
                  child: Text(
                    'History',
                    style: AppText.body3.copyWith(
                      color: AppColor.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: BlocBuilder<IAPBloc, IAPState>(
            builder: (context, iapState) {
              return BlocBuilder<WalletBloc, WalletState>(
                builder: (context, walletState) {
                  if (iapState is IAPErrorState ||
                      (walletState is WalletErrorState &&
                          (walletState.dashExceptionType == DashExceptionType.noConnectivity ||
                              walletState.dashExceptionType == DashExceptionType.timeout))) {
                    return ErrorScreen(
                      source: Position.walletScreen,
                      retryFunction: () {
                        BlocProvider.of<IAPBloc>(context).add(IAPRefreshEvent());
                        BlocProvider.of<WalletBloc>(context).add(WalletLoadEvent());
                      },
                      errorScreenType: ErrorScreenType.noInternet,
                    );
                  }

                  if (walletState is WalletErrorState) {
                    return ErrorScreen(
                      source: Position.walletScreen,
                      errorScreenType: ErrorScreenType.serverError,
                      retryFunction: () {
                        BlocProvider.of<IAPBloc>(context).add(IAPRefreshEvent());
                        BlocProvider.of<WalletBloc>(context).add(WalletLoadEvent());
                      },
                    );
                  }

                  return SafeArea(
                    bottom: false,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: MediaQuery.of(context).size.height,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(
                              AppSpacing.m,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Wallet',
                                      style: AppText.display,
                                    ),
                                    CoinArray(),
                                  ],
                                ),
                                const SizedBox(
                                  height: AppSpacing.xl,
                                ),
                                Text(
                                  'Choose a pack',
                                  style: AppText.heading2,
                                ),
                                const SizedBox(
                                  height: AppSpacing.m,
                                ),
                                Stack(
                                  children: [
                                    RefreshIndicator(
                                      color: Theme.of(context).indicatorColor,
                                      onRefresh: () async {
                                        Completer<void> completer = Completer();
                                        BlocProvider.of<WalletBloc>(context).add(WalletLoadEvent());
                                        BlocProvider.of<IAPBloc>(context).add(IAPRefreshEvent());
                                        BlocProvider.of<IAPBloc>(context).add(IAPRestorePurchasesEvent());

                                        final f1 = BlocProvider.of<WalletBloc>(context).awaitWalletLoad();

                                        Future.wait([f1]).then((value) => completer.complete());
                                        return completer.future;
                                      },
                                      child: SingleChildScrollView(
                                        physics: const AlwaysScrollableScrollPhysics(),
                                        child: ConstrainedBox(
                                          constraints: BoxConstraints(
                                            minHeight: MediaQuery.of(context).size.height / 2,
                                          ),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              DashcashPacks(
                                                onSelect: (Product p) {
                                                  setState(() {
                                                    selectedProduct = p;
                                                  });
                                                },
                                                position: Position.walletScreen,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(
                                  left: AppSpacing.xs,
                                  bottom: AppSpacing.xs,
                                ),
                                child: DashTouchable(
                                  name: AnalyticsEvent.walletScreenTnC,
                                  onTap: () {
                                    showDashBottomSheet(
                                      context: context,
                                      child: const TnCBottomSheet(),
                                    );
                                  },
                                  child: Container(
                                    child: Row(
                                      children: [
                                        Text(
                                          'Terms And Conditions',
                                          style: AppText.body3.copyWith(
                                            color: AppColor.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              Container(
                                width: double.infinity,
                                color: AppColor.black2,
                                padding: const EdgeInsets.all(
                                  AppSpacing.m,
                                ),
                                child: SafeArea(
                                  child: DashButton(
                                    suffix: selectedProduct != null
                                        ? Icon(
                                            Icons.arrow_forward,
                                            color: AppColor.baseWhite,
                                          )
                                        : null,
                                    disabled: selectedProduct == null,
                                    label: selectedProduct == null ? 'Select a pack to continue' : 'Pay now',
                                    onPressed: () {
                                      if (selectedProduct != null) {
                                        BlocProvider.of<IAPBloc>(context).add(
                                          IAPPurchaseInitiatedEvent(
                                            selectedProduct!,
                                          ),
                                        );
                                      }
                                    },
                                    name: AnalyticsEvent.initiateCheckout,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
