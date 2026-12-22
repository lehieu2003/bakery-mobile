import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:bakery_mobile/src/core/theme/app_spacing.dart';
import 'package:bakery_mobile/src/core/theme/app_theme.dart';
import 'package:bakery_mobile/src/features/admin/customers/domain/models/admin_customer.dart';
import 'package:bakery_mobile/src/shared/utils/format_utils.dart';
import 'package:bakery_mobile/src/shared/widgets/section_card_widget.dart';
import 'package:bakery_mobile/src/features/admin/customers/presentation/widgets/customer_detail/customer_section_margin.dart';

/// Recent payments: provider + order, amount, transaction id and status.
class CustomerRecentPaymentsCard extends StatelessWidget {
  const CustomerRecentPaymentsCard({super.key, required this.payments});

  final List<AdminCustomerPayment> payments;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SectionCardWidget(
      margin: customerSectionMargin,
      title: 'Thanh toán gần đây',
      child: payments.isEmpty
          ? const Text('Không có', style: TextStyle(color: AppTheme.warmBrown))
          : Column(
              children: [
                for (final (index, payment) in payments.indexed) ...[
                  if (index > 0) const Divider(),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${payment.provider} · ${payment.orderNumber}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        formatVnd(payment.amount),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const Gap(AppSpacing.xs),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      [
                        if (payment.transactionId != null)
                          'GD ${payment.transactionId}',
                        payment.status,
                        formatDateVi(payment.createdAt.toLocal()),
                      ].join(' · '),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.warmBrown,
                      ),
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}
