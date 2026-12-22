import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:bakery_mobile/src/core/theme/app_radius.dart';
import 'package:bakery_mobile/src/core/theme/app_spacing.dart';
import 'package:bakery_mobile/src/shared/widgets/initial_avatar_widget.dart';

class ProfileHeaderCard extends StatelessWidget {
  const ProfileHeaderCard({
    super.key,
    required this.email,
    required this.points,
    required this.isSaving,
    required this.onEdit,
    this.name,
    this.phone,
    this.level,
    this.currentTierLabel,
    this.discountPercent,
    this.eligibilityMessage,
    this.nextTierLabel,
    this.pointsNeeded,
  });

  final String? name;
  final String email;
  final String? phone;
  final String? level;
  final int points;
  final String? currentTierLabel;
  final double? discountPercent;
  final String? eligibilityMessage;
  final String? nextTierLabel;
  final int? pointsNeeded;
  final bool isSaving;
  final VoidCallback onEdit;

  /// One line on the way to the next tier. The server's message wins (it
  /// also covers the highest tier); otherwise the distance is spelled out
  /// here, and only while points are actually missing.
  String? _tierProgress() {
    final message = eligibilityMessage?.trim() ?? '';
    if (message.isNotEmpty) return message;
    final needed = pointsNeeded ?? 0;
    if (nextTierLabel == null || needed <= 0) return null;
    return 'Cần thêm $needed điểm để lên hạng $nextTierLabel';
  }

  @override
  Widget build(BuildContext context) {
    final tierProgress = _tierProgress();
    final displayName = (name?.trim().isNotEmpty ?? false)
        ? name!.trim()
        : 'Khách hàng';
    final displayLevel = (level?.trim().isNotEmpty ?? false)
        ? level!.trim()
        : 'SILVER';
    final tierLabel = (currentTierLabel?.trim().isNotEmpty ?? false)
        ? currentTierLabel!.trim()
        : displayLevel;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            Row(
              children: [
                InitialAvatarWidget(
                  name: displayName,
                  radius: 24,
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.primaryContainer,
                  foregroundColor: Theme.of(
                    context,
                  ).colorScheme.onPrimaryContainer,
                ),
                const Gap(AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const Gap(AppSpacing.xxs),
                      Text(
                        email,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      if (phone?.trim().isNotEmpty ?? false) ...[
                        const Gap(AppSpacing.xxs),
                        Text(
                          phone!.trim(),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  onPressed: isSaving ? null : onEdit,
                  icon: isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.edit_outlined),
                  tooltip: 'Sửa hồ sơ',
                ),
              ],
            ),
            const Gap(AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: _ProfileStatChip(
                    icon: Icons.workspace_premium_outlined,
                    label: 'Hạng',
                    value: tierLabel,
                  ),
                ),
                const Gap(AppSpacing.md),
                Expanded(
                  child: _ProfileStatChip(
                    icon: Icons.stars_outlined,
                    label: 'Điểm',
                    value: '$points',
                  ),
                ),
              ],
            ),
            if (discountPercent != null || tierProgress != null) ...[
              const Gap(AppSpacing.md),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.primaryContainer.withValues(alpha: 0.42),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (discountPercent != null)
                      Text(
                        'Giảm giá thành viên ${discountPercent!.toStringAsFixed(0)}%',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    if (tierProgress != null) ...[
                      const Gap(AppSpacing.xs),
                      Text(
                        tierProgress,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProfileStatChip extends StatelessWidget {
  const _ProfileStatChip({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18),
          const Gap(AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.bodySmall),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
