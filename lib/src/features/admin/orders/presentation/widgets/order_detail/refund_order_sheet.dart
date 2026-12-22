import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:bakery_mobile/src/core/theme/app_spacing.dart';
import 'package:bakery_mobile/src/core/theme/app_theme.dart';

/// Bottom sheet confirming a manual gateway refund, with an optional
/// reference for the audit log; pops with the trimmed note ('' when none),
/// or null when dismissed.
class RefundOrderSheet extends StatefulWidget {
  const RefundOrderSheet({super.key});

  @override
  State<RefundOrderSheet> createState() => _RefundSheetState();
}

class _RefundSheetState extends State<RefundOrderSheet> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
            'Ghi nhận đã hoàn tiền',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const Gap(AppSpacing.xs),
          const Text(
            'Chỉ xác nhận sau khi đã hoàn tiền thành công trên cổng thanh toán.',
            style: TextStyle(color: AppTheme.warmBrown),
          ),
          const Gap(AppSpacing.md),
          TextField(
            controller: _controller,
            maxLines: 3,
            minLines: 2,
            decoration: const InputDecoration(
              hintText: 'Mã hoàn tiền / ghi chú (không bắt buộc)',
            ),
          ),
          const Gap(AppSpacing.md),
          FilledButton(
            onPressed: () => Navigator.pop(context, _controller.text.trim()),
            child: const Text('Xác nhận đã hoàn tiền'),
          ),
        ],
      ),
    );
  }
}
