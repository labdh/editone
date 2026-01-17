import 'package:analytics/components/dash_impression.dart';
import 'package:analytics/enums/analytics_enum.dart';
import 'package:analytics/models/analytics_data.dart';
import 'package:component_library/component_library.dart';
import 'package:core/enums/store_product_enum.dart';
import 'package:core/models/entity.dart';
import 'package:core/models/product.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../bloc/iap_bloc/iap_bloc.dart';
import '../../../models/enums/positions.dart';
import '../../../utils/iap_utils.dart';
import 'components/product_card.dart';

class DashcashPacks extends StatefulWidget {
  final bool popOnTap;
  final Position position;
  final bool skipFirst;
  final void Function(Product product) onSelect;

  const DashcashPacks({
    super.key,
    this.popOnTap = false,
    required this.position,
    this.skipFirst = false,
    required this.onSelect,
  });

  @override
  State<DashcashPacks> createState() => _DashcashPacksState();
}

class _DashcashPacksState extends State<DashcashPacks> {
  int selectedIndex = -1;

  @override
  void initState() {
    IAPState state = BlocProvider.of<IAPBloc>(context).state;
    if (state is IAPInitialState) {
      BlocProvider.of<IAPBloc>(context).add(IAPRefreshEvent());
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<IAPBloc, IAPState>(
      builder: (context, state) {
        if (state is IAPUnavailableState) {
          return Center(
            child: Column(
              children: [
                const SizedBox(height: AppSpacing.m),
                Text(
                  'In-app purchases are not available on this device.',
                  style: AppText.heading2,
                ),
              ],
            ),
          );
        }

        if (state is! IAPAvailableState) {
          return Padding(
            padding: const EdgeInsets.only(
              top: AppSpacing.m,
            ),
            child: Center(
              child: const CircularProgressIndicator(),
            ),
          );
        }

        final purchasableProducts =
            state.products.where((e) => [StoreProductUnit.COIN].contains(e.storeProductDTO.unit)).toList();

        return purchasableProducts.isEmpty
            ? Center(
                child: Column(
                  children: [
                    const SizedBox(height: AppSpacing.m),
                    Text(
                      'No Dashcash packs available at this time. Please try again later.',
                      style: AppText.heading2,
                    ),
                  ],
                ),
              )
            : Column(
                children: List.generate(
                  purchasableProducts.length - (widget.skipFirst ? 1 : 0),
                  (index) {
                    return ProductCardWrapper(
                      selected: selectedIndex == index,
                      onSelect: (Product p) {
                        setState(() {
                          selectedIndex = index;
                        });
                        widget.onSelect(p);
                      },
                      position: widget.position,
                      product: purchasableProducts[index + (widget.skipFirst ? 1 : 0)],
                      popOnTap: widget.popOnTap,
                    );
                  },
                ),
              );
      },
    );
  }
}

class ProductCardWrapper extends StatelessWidget {
  final Position position;
  final Product product;
  final bool popOnTap;
  final void Function(Product product) onSelect;
  final bool selected;

  const ProductCardWrapper({
    super.key,
    required this.selected,
    required this.product,
    this.popOnTap = false,
    required this.position,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final type = product.storeProductDTO.metadata?.subType;

    return DashAnalytics(
      data: AnalyticsData(
        entityType: EntityType.product,
        id: product.storeProductDTO.storeProductId,
        source: position,
        properties: product.data,
      ),
      child: Builder(builder: (context) {
        return DashImpression(
          child: DashTouchable(
            enableImpressionTracking: true,
            visibilityName: '${product.storeProductDTO.storeProductId}+${type?.name}',
            name: AnalyticsEvent.initiateCheckout,
            onTap: () => onSelect(product),
            child: ProductCard(
              selected: selected,
              product: product,
            ),
          ),
        );
      }),
    );
  }
}
