import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:bakery_mobile/src/core/theme/app_radius.dart';
import 'package:bakery_mobile/src/core/theme/app_spacing.dart';
import 'package:bakery_mobile/src/core/theme/app_theme.dart';
import 'package:bakery_mobile/src/features/admin/orders/domain/models/admin_order.dart';
import 'package:bakery_mobile/src/features/admin/orders/presentation/widgets/order_detail/admin_order_section_margin.dart';
import 'package:bakery_mobile/src/shared/utils/format_utils.dart';
import 'package:bakery_mobile/src/shared/widgets/app_network_image_widget.dart';
import 'package:bakery_mobile/src/shared/widgets/section_card_widget.dart';

class AdminOrderItemsCard extends StatelessWidget {
  const AdminOrderItemsCard({super.key, required this.order});

  final AdminOrder order;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SectionCardWidget(
      margin: adminOrderSectionMargin,

      title: 'Sản phẩm (${order.items.length})',
      child: Column(
        children: [
          for (final item in order.items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppNetworkImageWidget(
                    url: item.imageUrl,
                    width: 48,
                    height: 48,
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                    backgroundColor: AppTheme.canvasCream,
                    emptyIcon: Icons.cake_outlined,
                    errorIcon: Icons.cake_outlined,
                    iconColor: AppTheme.warmBrown,
                  ),
                  const Gap(AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.name, style: theme.textTheme.bodyMedium),
                        if (item.message != null &&
                            item.message!.trim().isNotEmpty)
                          Text(
                            item.message!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontStyle: FontStyle.italic,
                              color: AppTheme.warmBrown,
                            ),
                          ),
                        Text(
                          '${item.quantity} × ${formatVnd(item.price)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppTheme.warmBrown,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    formatVnd(item.subtotal),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
