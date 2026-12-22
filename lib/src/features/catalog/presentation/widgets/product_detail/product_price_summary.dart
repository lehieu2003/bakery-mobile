import 'package:flutter/material.dart';

import 'package:bakery_mobile/src/core/theme/app_radius.dart';
import 'package:bakery_mobile/src/core/theme/app_spacing.dart';
import 'package:bakery_mobile/src/shared/utils/format_utils.dart';
import 'package:bakery_mobile/src/shared/widgets/summary_row_widget.dart';

/// Price breakdown box, shown only when it adds something to the price
/// above it: the price before a discount, or the price of the chosen size.
class ProductPriceSummary extends StatelessWidget {
  const ProductPriceSummary({
    super.key,
    required this.detailDiscount,
    required this.originalPrice,
    required this.currentPrice,
    required this.hasVariants,
  });

  final int? detailDiscount;
  final double? originalPrice;
  final double currentPrice;

  /// The product comes in sizes, so the price depends on the one chosen.
  final bool hasVariants;

  @override
  Widget build(BuildContext context) {
    if (detailDiscount == null && !hasVariants) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        spacing: AppSpacing.sm,
        children: [
          if (detailDiscount != null) ...[
            SummaryRowWidget(
              variant: SummaryRowVariant.emphasis,
              label: 'Giá trước ưu đãi',
              value: formatVnd(originalPrice!),
            ),
            SummaryRowWidget(
              variant: SummaryRowVariant.emphasis,
              label: 'Ưu đãi',
              value: '-$detailDiscount%',
            ),
          ],
          if (hasVariants)
            SummaryRowWidget(
              variant: SummaryRowVariant.emphasis,
              label: 'Giá đang chọn',
              value: formatVnd(currentPrice),
            ),
        ],
      ),
    );
  }
}
