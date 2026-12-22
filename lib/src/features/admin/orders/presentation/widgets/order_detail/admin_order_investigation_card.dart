import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:bakery_mobile/src/core/theme/app_spacing.dart';
import 'package:bakery_mobile/src/core/theme/app_theme.dart';
import 'package:bakery_mobile/src/features/admin/orders/domain/models/order_audit.dart';
import 'package:bakery_mobile/src/features/admin/orders/presentation/controllers/order_detail_view_model.dart';
import 'package:bakery_mobile/src/shared/utils/format_utils.dart';
import 'package:bakery_mobile/src/shared/utils/order_status_display.dart';
import 'package:bakery_mobile/src/shared/widgets/error_retry_widget.dart';
import 'package:bakery_mobile/src/shared/widgets/info_row_widget.dart';
import 'package:bakery_mobile/src/shared/widgets/loading_widget.dart';

/// Max callback events / reconciliation attempts shown (web parity).
const int _investigationLimit = 10;

class AdminOrderInvestigationCard extends StatelessWidget {
  const AdminOrderInvestigationCard({
    super.key,
    required this.state,
    required this.onExpand,
    required this.onRetry,
  });

  final OrderDetailState state;
  final VoidCallback onExpand;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        title: const Text('Điều tra thanh toán'),
        childrenPadding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        onExpansionChanged: (expanded) {
          if (expanded) onExpand();
        },
        children: [_content(context)],
      ),
    );
  }

  Widget _content(BuildContext context) {
    if (state.isLoadingInvestigation) {
      return const LoadingWidget();
    }
    if (state.investigationError != null) {
      return ErrorRetryWidget(
        message: state.investigationError!,
        onRetry: onRetry,
        compact: true,
      );
    }
    final data = state.investigation;
    if (data == null) return const SizedBox.shrink();

    final payment = data.payment;
    final events = data.callbackEvents.take(_investigationLimit).toList();
    final attempts = data.attempts.take(_investigationLimit).toList();
    final theme = Theme.of(context);
    final heading = theme.textTheme.labelLarge?.copyWith(
      fontWeight: FontWeight.w700,
    );
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: AppTheme.warmBrown,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InfoRowWidget(
          label: 'Trạng thái đơn',
          value: orderStatusLabel(data.orderStatus),
        ),
        InfoRowWidget(
          label: 'Thanh toán',
          value: payment == null
              ? 'Chưa có'
              : '${payment.provider} · ${payment.status} · '
                    '${formatVnd(payment.amount)}',
        ),
        const Gap(AppSpacing.sm),
        Text('Callback (${data.callbackEvents.length})', style: heading),
        if (events.isEmpty) Text('Không có', style: muted),
        for (final event in events) _eventLine(event, theme, muted),
        const Gap(AppSpacing.sm),
        Text('Đối soát (${data.attempts.length})', style: heading),
        if (attempts.isEmpty) Text('Không có', style: muted),
        for (final attempt in attempts)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Text(
              '${formatDateTimeVi(attempt.createdAt.toLocal())} · '
              '${attempt.provider} · ${attempt.outcome}'
              '${attempt.incomingStatus != null ? ' · ${attempt.incomingStatus}' : ''}',
              style: theme.textTheme.bodySmall,
            ),
          ),
      ],
    );
  }

  Widget _eventLine(
    OrderCallbackEvent event,
    ThemeData theme,
    TextStyle? muted,
  ) {
    final result = [
      if (event.outcome != null) event.outcome!,
      if (event.reason != null) event.reason!,
    ].join(' — ');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${event.provider} · ${event.event}',
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            '${formatDateTimeVi(event.createdAt.toLocal())}'
            '${result.isNotEmpty ? ' · $result' : ''}',
            style: muted,
          ),
        ],
      ),
    );
  }
}
