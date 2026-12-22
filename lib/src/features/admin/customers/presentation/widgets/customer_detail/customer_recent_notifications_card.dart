import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:bakery_mobile/src/core/theme/app_spacing.dart';
import 'package:bakery_mobile/src/core/theme/app_theme.dart';
import 'package:bakery_mobile/src/features/admin/customers/domain/models/admin_customer.dart';
import 'package:bakery_mobile/src/shared/utils/format_utils.dart';
import 'package:bakery_mobile/src/shared/widgets/section_card_widget.dart';
import 'package:bakery_mobile/src/features/admin/customers/presentation/widgets/customer_detail/customer_section_margin.dart';

/// Recent notification reads: title with a Đã đọc/Chưa đọc marker and the
/// publish date, closed by the 'X đã đọc · Y chưa đọc' summary line.
class CustomerRecentNotificationsCard extends StatelessWidget {
  const CustomerRecentNotificationsCard({
    super.key,
    required this.notifications,
    required this.summary,
  });

  final List<AdminCustomerNotification> notifications;
  final AdminNotificationSummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SectionCardWidget(
      margin: customerSectionMargin,
      title: 'Thông báo gần đây',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (notifications.isEmpty)
            const Text('Không có', style: TextStyle(color: AppTheme.warmBrown))
          else
            for (final (index, notification) in notifications.indexed) ...[
              if (index > 0) const Divider(),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      notification.title,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    notification.readAt == null ? 'Chưa đọc' : 'Đã đọc',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: notification.readAt == null
                          ? AppTheme.inkBrown
                          : AppTheme.warmBrown,
                      fontWeight: notification.readAt == null
                          ? FontWeight.w700
                          : FontWeight.w400,
                    ),
                  ),
                ],
              ),
              const Gap(AppSpacing.xs),
              Text(
                formatDateVi(
                  (notification.publishedAt ?? notification.createdAt)
                      .toLocal(),
                ),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppTheme.warmBrown,
                ),
              ),
            ],
          if (notifications.isNotEmpty) ...[
            const Gap(AppSpacing.sm),
            Text(
              '${summary.totalRead} đã đọc · ${summary.unreadPublished} chưa đọc',
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppTheme.warmBrown,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
