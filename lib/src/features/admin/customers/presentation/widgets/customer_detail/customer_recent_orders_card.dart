import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:bakery_mobile/src/core/theme/app_spacing.dart';
import 'package:bakery_mobile/src/core/theme/app_theme.dart';
import 'package:bakery_mobile/src/features/admin/customers/domain/models/admin_customer.dart';
import 'package:bakery_mobile/src/shared/utils/format_utils.dart';
import 'package:bakery_mobile/src/shared/widgets/section_card_widget.dart';
import 'package:bakery_mobile/src/shared/widgets/order_status_pill_widget.dart';
import 'package:bakery_mobile/src/features/admin/customers/presentation/widgets/customer_detail/customer_section_margin.dart';

/// Recent orders (≤10, newest first): order number + total, status pill and
/// the placed date.
class CustomerRecentOrdersCard extends StatelessWidget {
  const CustomerRecentOrdersCard({super.key, required this.orders});

  final List<AdminCustomerOrder> orders;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SectionCardWidget(
      margin: customerSectionMargin,
      title: 'Đơn gần đây',
      child: orders.isEmpty
          ? const Text('Không có', style: TextStyle(color: AppTheme.warmBrown))
          : Column(
              children: [
                for (final (index, order) in orders.indexed) ...[
                  if (index > 0) const Divider(),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          order.orderNumber,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        formatVnd(order.total),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const Gap(AppSpacing.xs),
                  Row(
                    children: [
                      OrderStatusPillWidget(status: order.status),
                      const Spacer(),
                      Text(
                        formatDateVi(order.createdAt.toLocal()),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppTheme.warmBrown,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
    );
  }
}
