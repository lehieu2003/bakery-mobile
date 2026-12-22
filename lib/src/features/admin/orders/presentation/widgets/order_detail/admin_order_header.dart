import 'package:flutter/material.dart';

import 'package:bakery_mobile/src/core/theme/app_theme.dart';
import 'package:bakery_mobile/src/features/admin/orders/domain/models/admin_order.dart';
import 'package:bakery_mobile/src/shared/utils/format_utils.dart';
import 'package:bakery_mobile/src/shared/widgets/order_status_pill_widget.dart';

class AdminOrderHeader extends StatelessWidget {
  const AdminOrderHeader({super.key, required this.order});

  final AdminOrder order;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                order.orderNumber,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppTheme.inkBrown,
                ),
              ),
              Text(
                'Tạo lúc ${formatDateTimeVi(order.createdAt.toLocal())}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppTheme.warmBrown,
                ),
              ),
            ],
          ),
        ),
        OrderStatusPillWidget(status: order.status),
      ],
    );
  }
}
