import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:bakery_mobile/src/core/theme/app_spacing.dart';
import 'package:bakery_mobile/src/shared/utils/format_utils.dart';

/// How far ahead a cake may be booked.
const _maxDaysAhead = 60;

/// The day to collect cakes baked to order. Optional: the shop confirms the
/// day by phone when none is chosen. The earliest day is tomorrow, since a
/// cake needs a day to make.
class CheckoutPickupDateCard extends StatelessWidget {
  const CheckoutPickupDateCard({
    super.key,
    required this.pickupDate,
    required this.isCreatingOrder,
    required this.onChanged,
  });

  final DateTime? pickupDate;
  final bool isCreatingOrder;
  final ValueChanged<DateTime?> onChanged;

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final current = pickupDate;
    final picked = await showDatePicker(
      context: context,
      firstDate: tomorrow,
      lastDate: DateTime(now.year, now.month, now.day + _maxDaysAhead),
      initialDate: current != null && !current.isBefore(tomorrow)
          ? current
          : tomorrow,
      helpText: 'Chọn ngày nhận bánh',
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final date = pickupDate;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ngày nhận bánh',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const Gap(AppSpacing.xs),
            Text(
              'Bánh làm theo đơn nên cần đặt trước ít nhất 1 ngày. '
              'Không chọn ngày thì tiệm sẽ gọi để hẹn.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const Gap(AppSpacing.md),
            Row(
              children: [
                OutlinedButton.icon(
                  onPressed: isCreatingOrder ? null : () => _pick(context),
                  icon: const Icon(Icons.event_outlined),
                  label: Text(
                    date == null ? 'Chọn ngày nhận' : formatDateVi(date),
                  ),
                ),
                if (date != null)
                  IconButton(
                    tooltip: 'Bỏ chọn ngày',
                    onPressed: isCreatingOrder ? null : () => onChanged(null),
                    icon: const Icon(Icons.close),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
