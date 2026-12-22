import 'package:flutter/material.dart';

import 'package:bakery_mobile/src/core/theme/app_spacing.dart';
import 'package:bakery_mobile/src/core/theme/app_theme.dart';
import 'package:bakery_mobile/src/features/admin/orders/domain/models/admin_order.dart';
import 'package:bakery_mobile/src/features/admin/orders/domain/models/order_status_transitions.dart';
import 'package:bakery_mobile/src/features/admin/orders/presentation/widgets/order_detail/admin_order_section_margin.dart';
import 'package:bakery_mobile/src/shared/utils/order_status_display.dart';
import 'package:bakery_mobile/src/shared/widgets/section_card_widget.dart';

class AdminOrderStatusSection extends StatelessWidget {
  const AdminOrderStatusSection({
    super.key,
    required this.order,
    required this.isUpdating,
    required this.onSelect,
  });

  final AdminOrder order;
  final bool isUpdating;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final next = nextStatuses(order.status);
    final Widget content;
    if (next.isEmpty) {
      content = Text(
        order.status == 'CANCELLED' ? 'Đơn đã huỷ' : 'Đơn đã hoàn tất',
        style: const TextStyle(color: AppTheme.warmBrown),
      );
    } else {
      content = Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final status in next)
            ActionChip(
              avatar: Icon(
                status == 'CANCELLED'
                    ? Icons.close
                    : Icons.arrow_forward_rounded,
                size: 18,
                color: orderStatusTextColor(status),
              ),
              label: Text(orderStatusLabel(status)),
              backgroundColor: orderStatusColor(status),
              labelStyle: TextStyle(
                color: orderStatusTextColor(status),
                fontWeight: FontWeight.w600,
              ),
              onPressed: isUpdating ? null : () => onSelect(status),
            ),
          if (isUpdating)
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
        ],
      );
    }
    return SectionCardWidget(
      margin: adminOrderSectionMargin,
      title: 'Cập nhật trạng thái',
      child: content,
    );
  }
}
