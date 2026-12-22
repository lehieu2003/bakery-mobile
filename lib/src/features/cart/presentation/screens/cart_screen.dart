import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import 'package:bakery_mobile/src/features/navigation/presentation/controllers/main_tab_controller.dart';
import 'package:bakery_mobile/src/features/membership/presentation/member_discount_label.dart';
import 'package:bakery_mobile/src/core/di/app_providers.dart';
import 'package:bakery_mobile/src/core/theme/app_theme.dart';
import 'package:bakery_mobile/src/core/utils/image_url.dart';
import 'package:bakery_mobile/src/features/cart/domain/models/cart_item.dart';
import 'package:bakery_mobile/src/features/cart/presentation/screens/checkout_screen.dart';
import 'package:bakery_mobile/src/features/catalog/presentation/screens/product_detail_screen.dart';
import 'package:bakery_mobile/src/shared/widgets/app_network_image_widget.dart';
import 'package:bakery_mobile/src/shared/utils/format_utils.dart';
import 'package:bakery_mobile/src/core/theme/app_radius.dart';
import 'package:bakery_mobile/src/core/theme/app_spacing.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartViewModelProvider);
    final auth = ref.watch(authViewModelProvider);
    final membership = ref.watch(membershipViewModelProvider);

    if (auth.user != null &&
        !membership.isLoading &&
        membership.benefits == null &&
        membership.errorMessage == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(membershipViewModelProvider.notifier).load();
      });
    }

    final discountPercent =
        membership.benefits?.currentTier.discountPercent ?? 0;
    final membershipDiscount = auth.user == null
        ? 0.0
        : (cart.subtotal * (discountPercent / 100)).roundToDouble();
    final estimatedTotal = cart.subtotal - membershipDiscount;

    return Scaffold(
      appBar: AppBar(title: const Text('Giỏ hàng')),
      body: cart.items.isEmpty
          ? const _EmptyCartView()
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.md,
                      0,
                    ),
                    itemCount: cart.items.length,
                    itemBuilder: (context, index) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: _CartTile(item: cart.items[index]),
                    ),
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(AppRadius.xl),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.shadowCartSummary,
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Text(
                                  'Tạm tính',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                                const Spacer(),
                                Text(
                                  formatVnd(cart.subtotal),
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                            if (auth.user != null && discountPercent > 0) ...[
                              const Gap(AppSpacing.sm),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      memberDiscountLabel(
                                        tierLabel: membership
                                            .benefits
                                            ?.currentTier
                                            .label,
                                        percent: discountPercent,
                                      ),
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodyMedium,
                                    ),
                                  ),
                                  Text(
                                    '-${formatVnd(membershipDiscount)}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(height: 20),
                              Row(
                                children: [
                                  Text(
                                    'Tổng cộng',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                  ),
                                  const Spacer(),
                                  Text(
                                    formatVnd(estimatedTotal),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                ],
                              ),
                            ] else if (auth.user == null) ...[
                              const Gap(AppSpacing.sm),
                              Text(
                                'Đăng nhập để nhận ưu đãi thành viên.',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                            const Gap(AppSpacing.md),
                            FilledButton.icon(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const CheckoutScreen(),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.payments_outlined),
                              label: const Text('Tiến hành thanh toán'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _CartTile extends ConsumerWidget {
  const _CartTile({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.read(cartViewModelProvider.notifier);
    final imageUrl = resolveImageUrl(item.imageUrl);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) =>
                ProductDetailScreen(productIdOrSlug: item.productId),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppNetworkImageWidget(
                url: imageUrl,
                width: 84,
                height: 84,
                borderRadius: BorderRadius.circular(AppRadius.md),
                emptyIcon: Icons.cake_outlined,
              ),
              const Gap(AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (item.variantName != null &&
                        item.variantName!.trim().isNotEmpty) ...[
                      const Gap(AppSpacing.xs),
                      Text(
                        item.variantName!,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                    const Gap(AppSpacing.sm),
                    Text(
                      formatVnd(item.price),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Gap(AppSpacing.sm),
                    Row(
                      children: [
                        _QtyButton(
                          icon: Icons.remove,
                          tooltip: 'Giảm số lượng',
                          onTap: () => cart.decrease(item),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                          ),
                          child: Text(
                            '${item.quantity}',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        _QtyButton(
                          icon: Icons.add,
                          tooltip: 'Tăng số lượng',
                          onTap: () => cart.increase(item),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: () => cart.remove(item),
                          icon: const Icon(Icons.delete_outline),
                          tooltip: 'Xóa khỏi giỏ',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const double _qtyCircleSize = 32;

/// A small round −/+ button; its touch target is the full 48dp.
class _QtyButton extends StatelessWidget {
  const _QtyButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      onPressed: onTap,
      tooltip: tooltip,
      icon: Icon(icon, size: 16),
      style: IconButton.styleFrom(
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        minimumSize: const Size.square(_qtyCircleSize),
        fixedSize: const Size.square(_qtyCircleSize),
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
    );
  }
}

class _EmptyCartView extends ConsumerWidget {
  const _EmptyCartView();

  /// The cart sits above the shell: close it onto the product list.
  void _browseProducts(BuildContext context, WidgetRef ref) {
    ref.read(mainTabProvider.notifier).select(MainTab.search);
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x3l),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Theme.of(context).colorScheme.primaryContainer,
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.shopping_bag_outlined,
                size: 42,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const Gap(AppSpacing.lg),
            Text(
              'Giỏ hàng trống',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const Gap(AppSpacing.sm),
            Text(
              'Chọn bánh và món tráng miệng yêu thích để bắt đầu đơn hàng.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const Gap(AppSpacing.xl),
            FilledButton(
              onPressed: () => _browseProducts(context, ref),
              child: const Text('Xem bánh'),
            ),
          ],
        ),
      ),
    );
  }
}
