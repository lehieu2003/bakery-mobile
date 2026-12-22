import 'package:flutter/material.dart';
import 'package:bakery_mobile/src/core/theme/app_spacing.dart';
import 'package:bakery_mobile/src/features/admin/categories/domain/models/admin_category.dart';

/// Category filter dropdown above the list: 'Tất cả danh mục' plus every
/// category of the flattened tree. The chosen id filters the loaded
/// products client-side.
class ProductCategoryDropdown extends StatelessWidget {
  const ProductCategoryDropdown({
    super.key,
    required this.categories,
    required this.value,
    required this.onChanged,
  });

  final List<AdminCategoryNode> categories;
  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    // Keep the selection valid when the chosen category is no longer in the
    // (possibly failed-to-load) tree.
    final effectiveValue = value != null && categories.any((c) => c.id == value)
        ? value
        : null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        0,
      ),
      child: DropdownButtonFormField<String?>(
        value: effectiveValue,
        isDense: true,
        decoration: const InputDecoration(
          prefixIcon: Icon(Icons.category_outlined),
          border: OutlineInputBorder(),
        ),
        items: [
          const DropdownMenuItem<String?>(
            value: null,
            child: Text('Tất cả danh mục'),
          ),
          for (final category in categories)
            DropdownMenuItem<String?>(
              value: category.id,
              child: Text(category.name),
            ),
        ],
        onChanged: categories.isEmpty ? null : onChanged,
      ),
    );
  }
}
