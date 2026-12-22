import 'package:flutter/material.dart';

import 'package:bakery_mobile/src/core/theme/app_theme.dart';
import 'package:bakery_mobile/src/features/admin/orders/domain/models/admin_order.dart';
import 'package:bakery_mobile/src/features/admin/orders/presentation/widgets/order_detail/admin_order_section_margin.dart';
import 'package:bakery_mobile/src/shared/utils/format_utils.dart';
import 'package:bakery_mobile/src/shared/widgets/info_row_widget.dart';
import 'package:bakery_mobile/src/shared/widgets/section_card_widget.dart';

class AdminOrderCustomerCard extends StatelessWidget {
  const AdminOrderCustomerCard({super.key, required this.order});

  final AdminOrder order;

  @override
  Widget build(BuildContext context) {
    final email = order.customerEmail ?? order.user?.email;
    final address = order.customerAddress;
    final memberLevel = order.user?.memberLevel;
    return SectionCardWidget(
      margin: adminOrderSectionMargin,

      title: 'Khách hàng',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  order.customerName,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              if (memberLevel != null && memberLevel.isNotEmpty)
                Chip(
                  label: Text(memberLevel),
                  visualDensity: VisualDensity.compact,
                  backgroundColor: AppTheme.blushPink,
                ),
            ],
          ),
          InfoRowWidget(label: 'Số điện thoại', value: order.customerPhone),
          if (email != null && email.isNotEmpty)
            InfoRowWidget(label: 'Email', value: email),
          if (address != null && address.isNotEmpty)
            InfoRowWidget(label: 'Địa chỉ', value: address),
          if (order.pickupDate != null)
            InfoRowWidget(
              label: 'Ngày nhận',
              value: formatDateVi(order.pickupDate!.toLocal()),
            ),
        ],
      ),
    );
  }
}
