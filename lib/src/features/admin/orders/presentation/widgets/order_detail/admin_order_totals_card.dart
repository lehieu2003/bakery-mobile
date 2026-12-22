import 'package:flutter/material.dart';

import 'package:bakery_mobile/src/features/admin/orders/domain/models/admin_order.dart';
import 'package:bakery_mobile/src/features/admin/orders/presentation/widgets/order_detail/admin_order_section_margin.dart';
import 'package:bakery_mobile/src/shared/utils/format_utils.dart';
import 'package:bakery_mobile/src/shared/widgets/section_card_widget.dart';
import 'package:bakery_mobile/src/shared/widgets/summary_row_widget.dart';

class AdminOrderTotalsCard extends StatelessWidget {
  const AdminOrderTotalsCard({super.key, required this.order});

  final AdminOrder order;

  @override
  Widget build(BuildContext context) {
    return SectionCardWidget(
      margin: adminOrderSectionMargin,

      title: 'Thanh toán đơn hàng',
      child: Column(
        children: [
          SummaryRowWidget(label: 'Tạm tính', value: formatVnd(order.subtotal)),
          if (order.deliveryFee > 0)
            SummaryRowWidget(
              label: 'Phí giao hàng',
              value: formatVnd(order.deliveryFee),
            ),
          if (order.discount > 0)
            SummaryRowWidget(
              label: 'Giảm giá',
              value: '-${formatVnd(order.discount)}',
            ),
          const Divider(),
          SummaryRowWidget(
            label: 'Tổng cộng',
            value: formatVnd(order.total),
            variant: SummaryRowVariant.total,
          ),
        ],
      ),
    );
  }
}
