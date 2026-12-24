import 'package:flutter/material.dart';

import 'package:bakery_mobile/src/core/theme/app_theme.dart';

class ProfileOrdersHeader extends StatelessWidget {
  const ProfileOrdersHeader({super.key, required this.onRefresh});

  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Lịch sử đơn hàng',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontFamily: AppTheme.fontSerif,
            fontWeight: FontWeight.w700,
          ),
        ),
        IconButton(
          onPressed: onRefresh,
          icon: const Icon(Icons.refresh),
          tooltip: 'Làm mới đơn hàng',
        ),
      ],
    );
  }
}
