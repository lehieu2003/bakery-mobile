import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:bakery_mobile/src/core/theme/app_spacing.dart';
import 'package:bakery_mobile/src/features/orders/domain/models/order.dart';

/// Lists the reorder items that could not be added in full, with the
/// server's guidance for each.
class ReorderUnavailableItemsSheet extends StatelessWidget {
  const ReorderUnavailableItemsSheet({super.key, required this.items});

  final List<ReorderUnavailableItem> items;

  @override
  Widget build(BuildContext context) {
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      children: [
        Text(
          'Món cần lưu ý',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const Gap(AppSpacing.md),
        ...items.map(
          (item) => ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(item.name),
            subtitle: Text(item.guidance),
            trailing: Text(
              '${item.availableQuantity}/${item.requestedQuantity}',
            ),
          ),
        ),
      ],
    );
  }
}
