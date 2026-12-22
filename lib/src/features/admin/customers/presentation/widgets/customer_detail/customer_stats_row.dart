import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:bakery_mobile/src/core/theme/app_radius.dart';
import 'package:bakery_mobile/src/core/theme/app_spacing.dart';
import 'package:bakery_mobile/src/core/theme/app_theme.dart';
import 'package:bakery_mobile/src/features/admin/customers/domain/models/admin_customer.dart';
import 'package:bakery_mobile/src/shared/utils/format_utils.dart';

/// The three stat tiles: order count, lifetime spend and loyalty points.
class CustomerStatsRow extends StatelessWidget {
  const CustomerStatsRow({super.key, required this.detail});

  final AdminCustomerDetail detail;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: _StatCard(label: 'Tổng đơn', value: '${detail.totalOrders}'),
          ),
          const Gap(AppSpacing.sm),
          Expanded(
            child: _StatCard(
              label: 'Tổng chi',
              value: formatVnd(detail.totalSpent),
            ),
          ),
          const Gap(AppSpacing.sm),
          Expanded(
            child: _StatCard(label: 'Điểm', value: '${detail.points}'),
          ),
        ],
      ),
    );
  }
}

/// One of the three stat tiles (Tổng đơn / Tổng chi / Điểm).
class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppTheme.canvasCream,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppTheme.blushPink),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: AppTheme.inkBrown,
              ),
            ),
          ),
          const Gap(AppSpacing.xs),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppTheme.warmBrown,
            ),
          ),
        ],
      ),
    );
  }
}
