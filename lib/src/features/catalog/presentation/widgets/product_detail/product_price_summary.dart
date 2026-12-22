import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:bakery_mobile/src/core/theme/app_radius.dart';
import 'package:bakery_mobile/src/core/theme/app_spacing.dart';
import 'package:bakery_mobile/src/shared/utils/format_utils.dart';
import 'package:bakery_mobile/src/shared/widgets/summary_row_widget.dart';

/// Price breakdown box: original price and discount (when any), the selected price and the product code.
class ProductPriceSummary extends StatelessWidget {
  const ProductPriceSummary({
    super.key,
    required this.detailDiscount,
    required this.originalPrice,
    required this.currentPrice,
    required this.productId,
  });

  final int? detailDiscount;
  final double? originalPrice;
  final double currentPrice;
  final String productId;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        children: [
          if (detailDiscount != null) ...[
            SummaryRowWidget(
              variant: SummaryRowVariant.emphasis,
              label: 'Giá trước ưu đãi',
              value: formatVnd(originalPrice!),
            ),
            const Gap(AppSpacing.sm),
            SummaryRowWidget(
              variant: SummaryRowVariant.emphasis,
              label: 'Ưu đãi',
              value: '-$detailDiscount%',
            ),
            const Gap(AppSpacing.sm),
          ],
          SummaryRowWidget(
            variant: SummaryRowVariant.emphasis,
            label: 'Giá đang chọn',
            value: formatVnd(currentPrice),
          ),
          const Gap(AppSpacing.sm),
          SummaryRowWidget(
            variant: SummaryRowVariant.emphasis,
            label: 'Mã sản phẩm',
            value: productId,
          ),
        ],
      ),
    );
  }
}
