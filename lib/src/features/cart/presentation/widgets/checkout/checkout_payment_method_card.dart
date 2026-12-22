import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:bakery_mobile/src/core/theme/app_spacing.dart';
import 'package:bakery_mobile/src/features/orders/domain/models/order.dart';

// No BANK_TRANSFER: the shop stopped taking bank transfers and bakery-web
// refuses new ones. Older orders paid that way still show it in their details.
const _paymentMethods = <String>['COD', 'MOMO', 'VNPAY'];
const _paymentMethodLabels = <String, String>{
  'MOMO': 'Ví MoMo',
  'VNPAY': 'VNPAY (QR/ATM/Visa)',
};

/// Cash is paid at the counter for pick-up and to the courier for delivery,
/// so its label follows the delivery method.
String _cashLabel(DeliveryMethod method) => switch (method) {
  DeliveryMethod.pickup => 'Tiền mặt tại tiệm',
  DeliveryMethod.delivery => 'Tiền mặt khi nhận hàng (COD)',
};

/// Checkout payment method chips.
class CheckoutPaymentMethodCard extends StatelessWidget {
  const CheckoutPaymentMethodCard({
    super.key,
    required this.paymentMethod,
    required this.deliveryMethod,
    required this.isCreatingOrder,
    required this.onChanged,
  });

  final String paymentMethod;
  final DeliveryMethod deliveryMethod;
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
                      label: Text(
                        method == 'COD'
                            ? _cashLabel(deliveryMethod)
                            : _paymentMethodLabels[method] ?? method,
                      ),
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
