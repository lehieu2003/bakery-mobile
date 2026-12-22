import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:bakery_mobile/src/core/theme/app_spacing.dart';
import 'package:bakery_mobile/src/core/theme/app_theme.dart';
import 'package:bakery_mobile/src/features/admin/customers/domain/models/admin_customer.dart';
import 'package:bakery_mobile/src/features/admin/customers/presentation/widgets/customer_edit_sheet.dart';
import 'package:bakery_mobile/src/features/admin/customers/presentation/widgets/member_level_badge.dart';
import 'package:bakery_mobile/src/shared/utils/format_utils.dart';
import 'package:bakery_mobile/src/shared/widgets/initial_avatar_widget.dart';

/// Identity block: avatar, name, email, member-tier badge, plus the phone /
/// joined date line and the 'Chỉnh sửa' button (Task 4 opens the sheet).
class CustomerHeaderCard extends StatelessWidget {
  const CustomerHeaderCard({
    super.key,
    required this.detail,
    required this.isSaving,
  });

  final AdminCustomerDetail detail;
  final bool isSaving;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasName = detail.name?.trim().isNotEmpty ?? false;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                InitialAvatarWidget(
                  name: hasName ? detail.name : detail.email,
                  radius: 24,
                  fallback: '?',
                ),
                const Gap(AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hasName ? detail.name! : detail.email,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppTheme.inkBrown,
                        ),
                      ),
                      Text(
                        detail.email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppTheme.warmBrown,
                        ),
                      ),
                    ],
                  ),
                ),
                const Gap(AppSpacing.sm),
                MemberLevelBadge(level: detail.memberLevel),
              ],
            ),
            const Gap(AppSpacing.sm),
            if (detail.phone != null && detail.phone!.trim().isNotEmpty)
              Text(detail.phone!, style: theme.textTheme.bodyMedium),
            Text(
              'Tham gia từ ${formatDateVi(detail.createdAt.toLocal())}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppTheme.warmBrown,
              ),
            ),
            const Gap(AppSpacing.sm),
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                onPressed: isSaving
                    ? null
                    : () => showCustomerEditSheet(context, detail),
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text('Chỉnh sửa'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
