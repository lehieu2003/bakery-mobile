import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:bakery_mobile/src/features/orders/domain/models/order.dart';
import 'package:bakery_mobile/src/features/orders/presentation/widgets/order_status_stepper.dart';
import 'package:bakery_mobile/src/shared/widgets/order_status_pill_widget.dart';
import 'package:bakery_mobile/src/core/theme/app_spacing.dart';
import 'package:bakery_mobile/src/features/orders/presentation/widgets/order_detail/order_detail_formatting.dart';

class OrderHeaderCard extends StatelessWidget {
  const OrderHeaderCard({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Đơn hàng #${order.orderNumber}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                OrderStatusPillWidget(status: order.status),
              ],
            ),
            const Gap(AppSpacing.sm),
            Text(
              'Ngày đặt: ${formatOrderDate(order.createdAt)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const Gap(AppSpacing.xl),
            OrderStatusStepper(status: order.status),
          ],
        ),
      ),
    );
  }
}
