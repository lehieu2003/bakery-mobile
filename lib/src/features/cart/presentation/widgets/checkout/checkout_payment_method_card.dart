import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:bakery_mobile/src/core/theme/app_spacing.dart';

const _paymentMethods = <String>['COD', 'BANK_TRANSFER', 'MOMO', 'VNPAY'];
const _paymentMethodLabels = <String, String>{
  'COD': 'Tiền mặt (COD)',
  'BANK_TRANSFER': 'Chuyển khoản',
  'MOMO': 'Ví MoMo',
  'VNPAY': 'VNPAY (QR/ATM/Visa)',
};

/// Checkout payment method chips.
class CheckoutPaymentMethodCard extends StatelessWidget {
  const CheckoutPaymentMethodCard({
    super.key,
    required this.paymentMethod,
    required this.isCreatingOrder,
    required this.onChanged,
  });

  final String paymentMethod;
  final bool isCreatingOrder;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Phương thức thanh toán',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const Gap(AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: _paymentMethods
                  .map(
                    (method) => ChoiceChip(
                      label: Text(_paymentMethodLabels[method] ?? method),
                      selected: paymentMethod == method,
                      onSelected: isCreatingOrder
                          ? null
                          : (_) => onChanged(method),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}
