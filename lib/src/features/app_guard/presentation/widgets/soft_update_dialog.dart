import 'package:flutter/material.dart';
import 'package:lehieu_app_guard/lehieu_app_guard.dart';

/// What the user chose in [SoftUpdateDialog].
enum SoftUpdateChoice { update, later }

/// Offers an optional update. Pops [SoftUpdateChoice.update] or
/// [SoftUpdateChoice.later]; dismissing it pops null.
class SoftUpdateDialog extends StatelessWidget {
  const SoftUpdateDialog({super.key, required this.update});

  final GuardSoftUpdate update;

  @override
  Widget build(BuildContext context) {
    final navigator = Navigator.of(context);
    return AlertDialog(
      title: const Text('Đã có phiên bản mới'),
      content: Text(
        update.message ??
            'Phiên bản ${update.latest} đã sẵn sàng. Cập nhật để dùng các '
                'tính năng và bản sửa lỗi mới nhất.',
      ),
      actions: [
        TextButton(
          onPressed: () => navigator.pop(SoftUpdateChoice.later),
          child: const Text('Để sau'),
        ),
        if (update.storeUrl != null)
          FilledButton(
            onPressed: () => navigator.pop(SoftUpdateChoice.update),
            child: const Text('Cập nhật'),
          ),
      ],
    );
  }
}
