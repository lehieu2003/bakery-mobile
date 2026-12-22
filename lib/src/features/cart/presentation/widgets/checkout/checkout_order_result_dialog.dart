import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:bakery_mobile/src/core/theme/app_spacing.dart';
import 'package:bakery_mobile/src/features/orders/domain/models/order.dart';
import 'package:bakery_mobile/src/shared/utils/format_utils.dart';

/// Shown once an order is placed: its number, the savings and — for online
/// payment — the payment link to open or copy.
Future<void> showCheckoutOrderResultDialog(
  BuildContext context,
  CreateOrderResult result,
) async {
  final title = result.paymentUrl != null
      ? 'Đã tạo đơn — cần thanh toán'
      : 'Đặt hàng thành công';
  // No status line: the create response carries none (a new order is
  // always PENDING), and a payment-init failure never reaches this dialog.
  final detailLines = <String>[
    'Mã đơn: ${result.order.orderNumber}',
    if (result.appliedIncentives.isNotEmpty)
      'Tiết kiệm: ${result.appliedIncentives.map((item) => '${item.code} -${formatVnd(item.discount)}').join(', ')}',
  ];

  await showDialog<void>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ...detailLines.map(
              (line) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: Text(line),
              ),
            ),
            if (result.paymentUrl != null) ...[
              const Gap(AppSpacing.sm),
              const Text(
                'Liên kết thanh toán',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const Gap(AppSpacing.xs),
              SelectableText(result.paymentUrl!),
            ],
          ],
        ),
        actions: [
          if (result.paymentUrl != null)
            TextButton(
              onPressed: () async {
                await Clipboard.setData(
                  ClipboardData(text: result.paymentUrl!),
                );
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Đã sao chép liên kết thanh toán'),
                    ),
                  );
                }
              },
              child: const Text('Sao chép liên kết'),
            ),
          if (result.paymentUrl != null)
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Để sau'),
            ),
          if (result.paymentUrl != null)
            FilledButton.icon(
              onPressed: () => _openPaymentUrl(context, result.paymentUrl!),
              icon: const Icon(Icons.open_in_new_rounded),
              label: const Text('Thanh toán ngay'),
            )
          else
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
        ],
      );
    },
  );
}

Future<void> _openPaymentUrl(BuildContext context, String rawUrl) async {
  final uri = Uri.tryParse(rawUrl);
  if (uri == null || !uri.hasScheme) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Liên kết thanh toán không hợp lệ')),
    );
    return;
  }

  final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!context.mounted) return;

  if (opened) {
    Navigator.of(context).pop();
    return;
  }

  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Không mở được liên kết thanh toán')),
  );
}
