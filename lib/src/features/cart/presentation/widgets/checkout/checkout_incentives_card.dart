import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:bakery_mobile/src/core/theme/app_spacing.dart';
import 'package:bakery_mobile/src/core/theme/app_theme.dart';
import 'package:bakery_mobile/src/features/orders/domain/models/order.dart';
import 'package:bakery_mobile/src/shared/utils/format_utils.dart';
import 'package:bakery_mobile/src/shared/widgets/app_text_input_widget.dart';

/// Suggested incentive chips shown before the user types a code.
const int _incentivesShown = 4;

class CheckoutIncentivesCard extends StatelessWidget {
  const CheckoutIncentivesCard({
    super.key,
    required this.controller,
    required this.selectedCodes,
    required this.availableIncentives,
    required this.isLoading,
    required this.isApplying,
    required this.onApply,
    required this.onApplyCode,
    required this.onRemoveCode,
    this.message,
    this.error,
  });

  final TextEditingController controller;
  final List<String> selectedCodes;
  final List<AvailableIncentive> availableIncentives;
  final bool isLoading;
  final bool isApplying;
  final VoidCallback onApply;
  final ValueChanged<String> onApplyCode;
  final ValueChanged<String> onRemoveCode;
  final String? message;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.local_offer_outlined,
                  color: AppTheme.warmBrown,
                  size: 20,
                ),
                const Gap(AppSpacing.sm),
                Text(
                  'Ưu đãi',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                if (isLoading)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
            const Gap(AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: AppTextInputWidget(
                    controller: controller,
                    textInputAction: TextInputAction.done,
                    labelText: 'Mã giảm giá',
                    prefixIcon: const Icon(Icons.confirmation_num_outlined),
                    enabled: !isApplying,
                    onSubmitted: (_) => onApply(),
                  ),
                ),
                const Gap(AppSpacing.sm),
                FilledButton(
                  onPressed: isApplying ? null : onApply,
                  child: isApplying
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Áp dụng'),
                ),
              ],
            ),
            if (selectedCodes.isNotEmpty) ...[
              const Gap(AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: selectedCodes
                    .map(
                      (code) => InputChip(
                        label: Text(code),
                        onDeleted: isApplying ? null : () => onRemoveCode(code),
                      ),
                    )
                    .toList(),
              ),
            ],
            if (availableIncentives.isNotEmpty) ...[
              const Gap(AppSpacing.md),
              Text(
                'Mã đang có',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: AppTheme.inkBrown,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Gap(AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: availableIncentives.take(_incentivesShown).map((
                  incentive,
                ) {
                  return ActionChip(
                    label: Text(_incentiveLabel(incentive)),
                    onPressed: isApplying
                        ? null
                        : () => onApplyCode(incentive.code),
                  );
                }).toList(),
              ),
            ],
            if (message != null) ...[
              const Gap(AppSpacing.sm),
              Text(
                message!,
                style: const TextStyle(
                  color: AppTheme.warmBrown,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            if (error != null) ...[
              const Gap(AppSpacing.sm),
              Text(
                error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _incentiveLabel(AvailableIncentive incentive) {
    final value = incentive.type == 'PERCENTAGE'
        ? '${incentive.value.toStringAsFixed(0)}%'
        : formatVnd(incentive.value);
    return '${incentive.code} • $value';
  }
}
