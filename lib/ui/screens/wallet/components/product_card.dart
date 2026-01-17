import 'package:component_library/component_library.dart';
import 'package:core/models/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final bool selected;

  const ProductCard({
    super.key,
    required this.product,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 100,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            child: ProductTag(
              type: product.storeProductDTO.metadata?.subType,
            ),
          ),
          Container(
            margin: const EdgeInsets.only(
              bottom: AppSpacing.m,
            ),
            decoration: BoxDecoration(
              color: selected ? AppColor.primary.withOpacity(0.2) : AppColor.gray2.withOpacity(0.2),
              borderRadius: BorderRadius.circular(AppBorder.m),
              border: Border.all(
                color: selected ? AppColor.primary : Colors.transparent,
              ),
            ),
            padding: EdgeInsets.only(
              left: AppSpacing.l,
              right: AppSpacing.l,
              top: product.storeProductDTO.metadata?.subType != null ? AppSpacing.xs : 0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Image.asset(
                          'assets/images/coin.png',
                          width: 24,
                          height: 24,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          '${product.coins}',
                          style: AppText.heading2.copyWith(height: 1),
                        ),
                        if ((product.storeProductDTO.metadata?.bonus ?? 0) > 0) ...[
                          Text(
                            ' + ',
                            style: AppText.heading2.copyWith(height: 1.5),
                          ),
                          Image.asset(
                            'assets/images/coin.png',
                            width: 12,
                            height: 12,
                          ),
                          const SizedBox(width: AppSpacing.xxs),
                          Text(
                            '${product.storeProductDTO.metadata!.bonus}',
                            style: AppText.body2.copyWith(height: 1.5),
                          )
                        ],
                      ],
                    ),
                    if (product.storeProductDTO.metadata?.hint != null) ...[
                      Padding(
                        padding: const EdgeInsets.only(
                          left: AppSpacing.xl,
                          top: AppSpacing.xxs,
                        ),
                        child: Row(
                          children: [
                            SvgPicture.asset(
                              'assets/svg/bulb-outline.svg',
                              width: 16,
                              height: 16,
                            ),
                            Text(
                              "${product.storeProductDTO.metadata?.hint}",
                              style: AppText.body3.copyWith(color: Color(0xFFFFE873)),
                            ),
                          ],
                        ),
                      )
                    ],
                  ],
                ),
                Text(
                  product.price,
                  style: AppText.heading3.copyWith(
                    height: 1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ProductTag extends StatelessWidget {
  final StoreProductSubType? type;

  const ProductTag({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    switch (type) {
      case null:
        return Container();
      case StoreProductSubType.starterPack:
        return Container(
          decoration: BoxDecoration(
            color: AppColor.primary,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(AppBorder.m),
              bottomRight: Radius.circular(AppBorder.m),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s,
              vertical: AppSpacing.xxs,
            ),
            child: Text(
              'Starter Pack',
              style: AppText.body3.copyWith(
                color: AppColor.baseWhite,
              ),
            ),
          ),
        );
      case StoreProductSubType.christmasPack:
        // TODO: Handle this case.
        throw UnimplementedError();
      default:
        return Container();
    }
  }
}
