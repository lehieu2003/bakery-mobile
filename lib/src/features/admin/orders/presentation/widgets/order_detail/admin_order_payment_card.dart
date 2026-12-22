import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:bakery_mobile/src/core/theme/app_radius.dart';
import 'package:bakery_mobile/src/core/theme/app_spacing.dart';
import 'package:bakery_mobile/src/features/admin/orders/domain/models/admin_order.dart';
import 'package:bakery_mobile/src/features/admin/orders/presentation/widgets/order_detail/admin_order_section_margin.dart';
import 'package:bakery_mobile/src/shared/utils/format_utils.dart';
import 'package:bakery_mobile/src/shared/widgets/info_row_widget.dart';
import 'package:bakery_mobile/src/shared/widgets/section_card_widget.dart';

class AdminOrderPaymentCard extends StatelessWidget {
  const AdminOrderPaymentCard({
    super.key,
    required this.order,
    required this.isUpdating,
    required this.onMarkRefunded,
  });

  final AdminOrder order;
  final bool isUpdating;
  final VoidCallback onMarkRefunded;

  @override
  Widget build(BuildContext context) {
    final payment = order.payment;
    return SectionCardWidget(
      margin: adminOrderSectionMargin,

      title: 'Thanh toán',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InfoRowWidget(
            label: 'Phương thức',
            value: order.paymentMethod ?? 'Chưa chọn',
          ),
          if (payment == null)
            const InfoRowWidget(label: 'Giao dịch', value: 'Chưa có')
          else ...[
            InfoRowWidget(label: 'Cổng', value: payment.provider),
            InfoRowWidget(label: 'Trạng thái', value: payment.status),
            InfoRowWidget(label: 'Số tiền', value: formatVnd(payment.amount)),
            if (payment.transactionId != null)
              InfoRowWidget(
                label: 'Mã giao dịch',
                value: payment.transactionId!,
              ),
          ],
          if (order.isAwaitingRefund) ...[
            const Gap(AppSpacing.sm),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Cần hoàn tiền',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.onErrorContainer,
                    ),
                  ),
                  const Gap(AppSpacing.xs),
                  Text(
                    'Đơn đã huỷ sau khi khách thanh toán. Hoàn tiền trên cổng '
                    '${payment?.provider ?? 'thanh toán'} rồi ghi nhận tại đây.',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onErrorContainer,
                    ),
                  ),
                  const Gap(AppSpacing.sm),
                  OutlinedButton(
                    onPressed: isUpdating ? null : onMarkRefunded,
                    child: const Text('Đã hoàn tiền'),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
