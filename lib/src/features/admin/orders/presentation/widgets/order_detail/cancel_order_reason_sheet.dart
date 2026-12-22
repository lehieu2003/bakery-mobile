import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:bakery_mobile/src/core/theme/app_spacing.dart';
import 'package:bakery_mobile/src/core/theme/app_theme.dart';

/// Bottom sheet asking for the (mandatory) cancellation reason; pops with the
/// trimmed reason, or null when dismissed.
class CancelOrderReasonSheet extends StatefulWidget {
  const CancelOrderReasonSheet({super.key, this.paidVia});

  /// Gateway the customer already paid through, if any: cancelling does not
  /// refund them, so the sheet warns about the manual refund.
  final String? paidVia;

  @override
  State<CancelOrderReasonSheet> createState() => _CancelReasonSheetState();
}

class _CancelReasonSheetState extends State<CancelOrderReasonSheet> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reason = _controller.text.trim();
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Huỷ đơn hàng',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const Gap(AppSpacing.xs),
          const Text(
            'Lý do huỷ sẽ được lưu vào nhật ký đơn.',
            style: TextStyle(color: AppTheme.warmBrown),
          ),
          if (widget.paidVia != null) ...[
            const Gap(AppSpacing.sm),
            Text(
              'Khách đã thanh toán qua ${widget.paidVia}. Huỷ đơn không tự '
              'hoàn tiền: đơn sẽ được đánh dấu "Cần hoàn tiền" cho tới khi '
              'bạn hoàn trên cổng thanh toán và ghi nhận.',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const Gap(AppSpacing.md),
          TextField(
            controller: _controller,
            autofocus: true,
            maxLines: 3,
            minLines: 2,
            decoration: const InputDecoration(hintText: 'Nhập lý do huỷ'),
            onChanged: (_) => setState(() {}),
          ),
          const Gap(AppSpacing.md),
          FilledButton(
            onPressed: reason.isEmpty
                ? null
                : () => Navigator.pop(context, reason),
            child: const Text('Xác nhận huỷ'),
          ),
        ],
      ),
    );
  }
}
