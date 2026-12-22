import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:bakery_mobile/src/core/theme/app_spacing.dart';
import 'package:bakery_mobile/src/core/theme/app_theme.dart';
import 'package:bakery_mobile/src/features/cart/domain/models/cart_item.dart';
import 'package:bakery_mobile/src/features/orders/domain/models/order.dart';
import 'package:bakery_mobile/src/shared/utils/format_utils.dart';
import 'package:bakery_mobile/src/shared/widgets/summary_row_widget.dart';

/// Checkout order summary: lines, discounts, delivery fee (with a retry
/// when the fee-aware preview failed) and the total.
class CheckoutOrderSummaryCard extends StatelessWidget {
  const CheckoutOrderSummaryCard({
    super.key,
    required this.items,
    required this.membershipDiscount,
    required this.couponDiscount,
    required this.isDelivery,
    required this.pricing,
    required this.isLoadingIncentives,
    required this.isApplyingIncentive,
    required this.onRetryPricing,
    required this.total,
    this.memberDiscountLabel = 'Ưu đãi thành viên',
  });

  final List<CartItem> items;
  final double membershipDiscount;
  final double couponDiscount;
  final bool isDelivery;
  final PreviewIncentiveResult? pricing;
  final bool isLoadingIncentives;
  final bool isApplyingIncentive;
  final VoidCallback onRetryPricing;
  final double total;

  /// Same wording as the cart's discount line (see `memberDiscountLabel`).
  final String memberDiscountLabel;

  @override
  Widget build(BuildContext context) {
    final pricing = this.pricing;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tóm tắt đơn hàng',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const Gap(AppSpacing.sm),
            ...items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${item.quantity} x ${item.name}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(formatVnd(item.lineTotal)),
                  ],
                ),
              ),
            ),
            const Divider(height: 20),
            if (membershipDiscount > 0)
              SummaryRowWidget(
                variant: SummaryRowVariant.emphasis,
                label: memberDiscountLabel,
                value: '-${formatVnd(membershipDiscount)}',
                valueColor: AppTheme.warmBrown,
              ),
            if (couponDiscount > 0)
              SummaryRowWidget(
                variant: SummaryRowVariant.emphasis,
                label: 'Mã giảm giá',
                value: '-${formatVnd(couponDiscount)}',
                valueColor: AppTheme.warmBrown,
              ),
            if (isDelivery)
              SummaryRowWidget(
                label: 'Phí giao hàng',
                value: pricing == null
                    ? '—'
                    : pricing.deliveryFee > 0
                    ? formatVnd(pricing.deliveryFee)
                    : 'Miễn phí',
              ),
            if (isDelivery &&
                pricing == null &&
                !isLoadingIncentives &&
                !isApplyingIncentive)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: onRetryPricing,
                  child: const Text('Không tải được phí giao hàng · Thử lại'),
                ),
              ),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Tổng cộng',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                Text(
                  formatVnd(total),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
