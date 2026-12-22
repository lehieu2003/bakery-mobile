import 'package:flutter/material.dart';
import 'package:bakery_mobile/src/core/theme/app_spacing.dart';
import 'package:bakery_mobile/src/core/theme/app_theme.dart';

/// Contextual bar shown while products are selected: cancel X, 'N đã chọn',
/// bulk-delete action (a spinner while the deletes run).
class ProductSelectionBar extends StatelessWidget {
  const ProductSelectionBar({
    super.key,
    required this.count,
    required this.isDeleting,
    required this.onCancel,
    required this.onDelete,
  });

  final int count;
  final bool isDeleting;
  final VoidCallback onCancel;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.primaryPink,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        child: Row(
          children: [
            IconButton(
              tooltip: 'Huỷ chọn',
              icon: const Icon(Icons.close),
              color: AppTheme.inkBrown,
              onPressed: onCancel,
            ),
            Expanded(
              child: Text(
                '$count đã chọn',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppTheme.inkBrown,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (isDeleting)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              IconButton(
                tooltip: 'Xóa đã chọn',
                icon: const Icon(Icons.delete_outline),
                color: AppTheme.inkBrown,
                onPressed: onDelete,
              ),
          ],
        ),
      ),
    );
  }
}
