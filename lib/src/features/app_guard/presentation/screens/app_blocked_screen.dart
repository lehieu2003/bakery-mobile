import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:lehieu_app_guard/lehieu_app_guard.dart';

import 'package:bakery_mobile/src/core/theme/app_spacing.dart';
import 'package:bakery_mobile/src/core/theme/app_theme.dart';

/// Size of the glyph above the title.
const double _iconSize = 56;

/// Full screen shown instead of the app while it is under maintenance or
/// the installed version is below the minimum.
class AppBlockedScreen extends StatelessWidget {
  const AppBlockedScreen({
    super.key,
    required this.status,
    required this.onRetry,
    required this.onUpdate,
  });

  /// Key of the action button — for tests and finders.
  static const Key actionButtonKey = Key('app_blocked.action');

  /// [GuardMaintenance] or [GuardForceUpdate].
  final GuardState status;

  /// Maintenance: checks the policy again.
  final VoidCallback onRetry;

  /// Forced update: opens the store page.
  final ValueChanged<Uri> onUpdate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (icon, title, message, action) = switch (status) {
      GuardForceUpdate(
        :final current,
        :final minimum,
        :final message,
        :final storeUrl,
      ) =>
        (
          Icons.system_update_rounded,
          'Cần cập nhật ứng dụng',
          message ??
              'Phiên bản $current không còn được hỗ trợ. Vui lòng cập nhật '
                  'lên $minimum hoặc mới hơn để tiếp tục.',
          storeUrl == null
              ? null
              : FilledButton.icon(
                  key: actionButtonKey,
                  onPressed: () => onUpdate(storeUrl),
                  icon: const Icon(Icons.download_rounded),
                  label: const Text('Cập nhật ngay'),
                ),
        ),
      GuardMaintenance(:final message) => (
        Icons.construction_rounded,
        'Đang bảo trì',
        message ?? 'Hệ thống đang được bảo trì. Vui lòng quay lại sau ít phút.',
        FilledButton.icon(
          key: actionButtonKey,
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('Thử lại'),
        ),
      ),
      GuardSoftUpdate() || GuardReady() => throw ArgumentError.value(
        status,
        'status',
        'does not block the app',
      ),
    };

    return Scaffold(
      backgroundColor: AppTheme.canvasCream,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: _iconSize, color: AppTheme.warmBrown),
                const Gap(AppSpacing.lg),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: AppTheme.inkBrown,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Gap(AppSpacing.sm),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textMuted,
                  ),
                ),
                if (action != null) ...[const Gap(AppSpacing.xxl), action],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
