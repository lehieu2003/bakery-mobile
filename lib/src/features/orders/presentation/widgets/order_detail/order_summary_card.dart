import 'package:flutter/material.dart';
import 'package:bakery_mobile/src/features/orders/domain/models/order.dart';
import 'package:bakery_mobile/src/shared/widgets/section_card_widget.dart';
import 'package:bakery_mobile/src/shared/widgets/summary_row_widget.dart';
import 'package:bakery_mobile/src/features/orders/presentation/widgets/order_detail/order_detail_formatting.dart';

class OrderSummaryCard extends StatelessWidget {
  const OrderSummaryCard({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return SectionCardWidget(
      child: Column(
        children: [
          SummaryRowWidget(
            label: 'Tạm tính',
            value: formatOrderMoney(order.computedSubtotal),
          ),
          SummaryRowWidget(
            label: 'Giảm giá',
            value: order.discount > 0
                ? '-${formatOrderMoney(order.discount)}'
                : formatOrderMoney(0),
          ),
          SummaryRowWidget(
            label: 'Phí giao hàng',
            value: formatOrderMoney(order.deliveryFee),
          ),
          const Divider(height: 16),
          SummaryRowWidget(
            label: 'Tổng cộng',
            value: formatOrderMoney(order.total),
            variant: SummaryRowVariant.total,
            valueColor: Theme.of(context).colorScheme.primary,
          ),
        ],
      ),
    );
  }
}
