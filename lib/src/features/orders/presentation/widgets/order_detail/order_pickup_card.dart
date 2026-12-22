import 'package:flutter/material.dart';
import 'package:bakery_mobile/src/features/orders/domain/models/order.dart';
import 'package:bakery_mobile/src/shared/widgets/section_card_widget.dart';
import 'package:bakery_mobile/src/shared/widgets/info_row_widget.dart';
import 'package:bakery_mobile/src/features/orders/presentation/widgets/order_detail/order_detail_formatting.dart';

class OrderPickupCard extends StatelessWidget {
  const OrderPickupCard({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final address = order.customerAddress?.trim() ?? '';

    return SectionCardWidget(
      title: 'Nhận hàng',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (order.pickupDate != null)
            InfoRowWidget(
              label: 'Ngày nhận',
              value: formatOrderDate(order.pickupDate!),
            ),
          if (address.isNotEmpty)
            InfoRowWidget(label: 'Địa chỉ', value: address),
        ],
      ),
    );
  }
}
