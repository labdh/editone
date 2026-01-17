import 'package:analytics/enums/analytics_enum.dart';
import 'package:component_library/component_library.dart';
import 'package:core/models/product.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../bloc/iap_bloc/iap_bloc.dart';
import '../../../models/enums/positions.dart';
import 'dash_cash_packs.dart';

class WalletBottomSheet extends StatefulWidget {
  const WalletBottomSheet({super.key});

  @override
  State<WalletBottomSheet> createState() => _WalletBottomSheetState();
}

class _WalletBottomSheetState extends State<WalletBottomSheet> {
  Product? selectedProduct;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.5,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Text(
            'Choose a pack',
            style: AppText.heading2,
          ),
          const SizedBox(
            height: AppSpacing.m,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.m,
            ),
            child: SingleChildScrollView(
              child: DashcashPacks(
                onSelect: (Product p) {
                  setState(() {
                    selectedProduct = p;
                  });
                },
                position: Position.walletBottomSheet,
                popOnTap: true,
              ),
            ),
          ),
          Spacer(),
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
    );
  }
}

void showWalletBottomSheet(BuildContext context) {
  BlocProvider.of<IAPBloc>(context).add(IAPRefreshEvent());
  showDashBottomSheet(
    context: context,
    child: const WalletBottomSheet(),
  );
}
