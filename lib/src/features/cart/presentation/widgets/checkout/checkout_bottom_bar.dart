import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:bakery_mobile/src/core/theme/app_spacing.dart';
import 'package:bakery_mobile/src/shared/utils/format_utils.dart';

const double _progressSize = 18;

/// The amount to pay and the order button, pinned below the checkout form so
/// both stay in reach however far the customer scrolls.
class CheckoutBottomBar extends StatelessWidget {
  const CheckoutBottomBar({
    super.key,
    required this.total,
    required this.canPlaceOrder,
    required this.isCreatingOrder,
    required this.isOnline,
    required this.errorMessage,
    required this.onPlaceOrder,
  });

  final double total;
  final bool canPlaceOrder;
  final bool isCreatingOrder;
  final bool isOnline;
  final String? errorMessage;
  final VoidCallback onPlaceOrder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final errorStyle = TextStyle(color: theme.colorScheme.error);
    return Material(
      color: theme.colorScheme.surface,
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!isOnline) ...[
                Text(
                  'Đang mất kết nối mạng — kết nối lại để đặt hàng.',
                  textAlign: TextAlign.center,
                  style: errorStyle,
                ),
                const Gap(AppSpacing.sm),
              ],
              if (errorMessage != null) ...[
                Text(errorMessage!, style: errorStyle),
                const Gap(AppSpacing.sm),
              ],
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Tổng thanh toán',
                          style: theme.textTheme.bodySmall,
                        ),
                        Text(
                          formatVnd(total),
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  FilledButton(
                    onPressed: canPlaceOrder ? onPlaceOrder : null,
                    child: isCreatingOrder
                        ? const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox.square(
                                dimension: _progressSize,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                              Gap(AppSpacing.md),
                              Text('Đang tạo đơn…'),
                            ],
                          )
                        : const Text('Đặt hàng'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
