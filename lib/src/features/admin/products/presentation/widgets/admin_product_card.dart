import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:bakery_mobile/src/core/theme/app_spacing.dart';
import 'package:bakery_mobile/src/core/theme/app_theme.dart';
import 'package:bakery_mobile/src/features/admin/products/domain/models/admin_product.dart';
import 'package:bakery_mobile/src/shared/utils/format_utils.dart';
import 'package:bakery_mobile/src/shared/widgets/app_network_image_widget.dart';

/// One row of the admin products list: thumbnail, name, price (+ crossed-out
/// pre-sale price), stock and the status pill. Long-press enters selection
/// mode; in it, tapping toggles the card's checkbox.
class AdminProductCard extends StatelessWidget {
  const AdminProductCard({
    super.key,
    required this.product,
    required this.isSelecting,
    required this.isSelected,
    required this.onToggleSelect,
    required this.onOpen,
  });

  final AdminProductListItem product;
  final VoidCallback onOpen;
  final bool isSelecting;
  final bool isSelected;
  final VoidCallback onToggleSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: AppTheme.warmBrown,
    );
    // The server sends 0 (or null) when the product is not on sale.
    final onSale = product.comparePrice != null && product.comparePrice! > 0;

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      clipBehavior: Clip.antiAlias,
      color: isSelected ? theme.colorScheme.primaryContainer : null,
      child: InkWell(
        onTap: isSelecting ? onToggleSelect : onOpen,
        onLongPress: onToggleSelect,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              if (isSelecting) ...[
                Checkbox(value: isSelected, onChanged: (_) => onToggleSelect()),
                const Gap(AppSpacing.sm),
              ],
              AppNetworkImageWidget(
                url: product.thumbnailUrl,
                width: 56,
                height: 56,
                borderRadius: BorderRadius.circular(8),
                iconSize: 24,
              ),
              const Gap(AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.inkBrown,
                      ),
                    ),
                    const Gap(AppSpacing.xs),
                    Row(
                      children: [
                        Text(
                          formatVnd(product.price),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (onSale) ...[
                          const Gap(AppSpacing.sm),
                          Text(
                            formatVnd(product.comparePrice!),
                            style: muted?.copyWith(
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const Gap(AppSpacing.xs),
                    Text(
                      'Kho: ${product.stock}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: muted,
                    ),
                  ],
                ),
              ),
              const Gap(AppSpacing.sm),
              _StatusPill(isActive: product.isActive),
            ],
          ),
        ),
      ),
    );
  }
}

/// Status pill: 'Đang bán' on soft green, 'Tạm ngừng' on neutral grey
/// (Tailwind hues like the web admin / member-level badge).
class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.isActive});

  final bool isActive;

  @override
  Widget build(BuildContext context) {
    const activeStyle = (
      background: Color(0xFFECFDF5),
      foreground: Color(0xFF047857),
      border: Color(0xFFA7F3D0),
    );
    const inactiveStyle = (
      background: Color(0xFFF3F4F6),
      foreground: Color(0xFF4B5563),
      border: Color(0xFFE5E7EB),
    );
    final style = isActive ? activeStyle : inactiveStyle;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: style.background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: style.border),
      ),
      child: Text(
        isActive ? 'Đang bán' : 'Tạm ngừng',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
          color: style.foreground,
        ),
      ),
    );
  }
}
