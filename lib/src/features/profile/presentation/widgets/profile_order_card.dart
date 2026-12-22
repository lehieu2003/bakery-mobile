import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:bakery_mobile/src/core/theme/app_radius.dart';
import 'package:bakery_mobile/src/core/theme/app_spacing.dart';
import 'package:bakery_mobile/src/core/utils/image_url.dart';
import 'package:bakery_mobile/src/features/orders/domain/models/order.dart';
import 'package:bakery_mobile/src/shared/utils/format_utils.dart';
import 'package:bakery_mobile/src/shared/widgets/app_network_image_widget.dart';
import 'package:bakery_mobile/src/shared/widgets/order_status_pill_widget.dart';

/// Side of the first product's photo at the start of the card.
const double _thumbnailSize = 48;

class ProfileOrderCard extends StatelessWidget {
  const ProfileOrderCard({
    super.key,
    required this.order,
    required this.pointsEarned,
    required this.isPreparingReorder,
    required this.onReorder,
    required this.onOpenDetail,
  });

  final Order order;

  /// Membership points this order earns; null while the membership rules
  /// are not loaded (nothing is shown rather than a guessed number).
  final int? pointsEarned;
  final bool isPreparingReorder;
  final VoidCallback onReorder;
  final VoidCallback onOpenDetail;

  @override
  Widget build(BuildContext context) {
    final firstItemImage = order.orderItems.isNotEmpty
        ? resolveImageUrl(order.orderItems.first.imageUrl)
        : '';
    final firstItemName = order.orderItems.isNotEmpty
        ? order.orderItems.first.name
        : 'Chưa có món';
    final extraItems = order.orderItems.length > 1
        ? ' +${order.orderItems.length - 1} món khác'
        : '';
    final createdAt = order.createdAt.toLocal();
    final dateText =
        '${createdAt.day.toString().padLeft(2, '0')}/${createdAt.month.toString().padLeft(2, '0')}/${createdAt.year} ${createdAt.hour.toString().padLeft(2, '0')}:${createdAt.minute.toString().padLeft(2, '0')}';
    final canReorder = order.status.toUpperCase() == 'COMPLETED';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpenDetail,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
          ),
          child: Column(
            children: [
              Row(
                children: [
                  AppNetworkImageWidget(
                    url: firstItemImage,
                    width: _thumbnailSize,
                    height: _thumbnailSize,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerHighest,
                    emptyIcon: Icons.bakery_dining_outlined,
                    errorIcon: Icons.bakery_dining_outlined,
                    iconSize: 22,
                    iconColor: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const Gap(AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // The full number is what the customer reads out
                        // when calling the shop, so the status pill gets its
                        // own line instead of squeezing it.
                        Text(
                          '#${order.orderNumber}',
                          // Wraps at very large text rather than losing digits.
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const Gap(AppSpacing.xs),
                        OrderStatusPillWidget(status: order.status),
                        const Gap(AppSpacing.xs),
                        Text(
                          '$firstItemName$extraItems',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const Gap(AppSpacing.xxs),
                        Text(
                          dateText,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const Gap(AppSpacing.md),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        formatVnd(order.total),
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (pointsEarned != null) ...[
                        const Gap(AppSpacing.xxs),
                        Text(
                          '+${pointsEarned!} điểm',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
              if (canReorder) ...[
                const Gap(AppSpacing.md),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: isPreparingReorder ? null : onReorder,
                    icon: isPreparingReorder
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.replay_outlined),
                    label: Text(
                      isPreparingReorder
                          ? 'Đang chuẩn bị đặt lại...'
                          : 'Đặt lại đơn',
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
