import 'package:flutter/material.dart';

import 'package:bakery_mobile/src/core/theme/app_radius.dart';
import 'package:bakery_mobile/src/core/theme/app_spacing.dart';
import 'package:bakery_mobile/src/core/theme/app_theme.dart';

/// "Còn N sản phẩm" / "Hết hàng" pill.
class ProductStockBadge extends StatelessWidget {
  const ProductStockBadge({super.key, required this.stock});

  final int stock;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: stock > 0 ? AppTheme.stockAvailableBg : AppTheme.stockOutBg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        stock > 0 ? 'Còn $stock sản phẩm' : 'Hết hàng',
        style: TextStyle(
          color: stock > 0
              ? AppTheme.stockAvailableText
              : AppTheme.stockOutText,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
