import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:bakery_mobile/src/core/theme/app_spacing.dart';
import 'package:bakery_mobile/src/features/catalog/domain/models/product.dart';
import 'package:bakery_mobile/src/features/catalog/presentation/widgets/home_product_card.dart';

/// Horizontal strip of related product cards.
class RelatedProductsRail extends StatelessWidget {
  const RelatedProductsRail({super.key, required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 252,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: products.length,
        separatorBuilder: (_, __) => const Gap(AppSpacing.md),
        itemBuilder: (context, index) {
          return SizedBox(
            width: 166,
            child: HomeProductCard(product: products[index]),
          );
        },
      ),
    );
  }
}
