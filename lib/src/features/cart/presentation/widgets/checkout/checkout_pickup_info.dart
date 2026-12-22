import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:bakery_mobile/src/core/config/shop_info.dart';
import 'package:bakery_mobile/src/core/theme/app_radius.dart';
import 'package:bakery_mobile/src/core/theme/app_spacing.dart';

const double _iconSize = 18;

/// Where and when a pick-up order is collected.
class CheckoutPickupInfo extends StatelessWidget {
  const CheckoutPickupInfo({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    Widget row(IconData icon, String text) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: _iconSize, color: scheme.primary),
        const Gap(AppSpacing.sm),
        Expanded(child: Text(text, style: textTheme.bodyMedium)),
      ],
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          Text(
            'Nhận bánh tại tiệm',
            style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          row(Icons.location_on_outlined, ShopInfo.address),
          row(Icons.schedule_outlined, ShopInfo.openingHours),
          row(Icons.phone_outlined, ShopInfo.phone),
        ],
      ),
    );
  }
}
