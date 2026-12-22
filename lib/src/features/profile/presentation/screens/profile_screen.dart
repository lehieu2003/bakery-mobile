import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import 'package:bakery_mobile/src/core/di/app_providers.dart';
import 'package:bakery_mobile/src/shared/widgets/app_text_input_widget.dart';
import 'package:bakery_mobile/src/shared/widgets/skeleton_order_card_widget.dart';
import 'package:bakery_mobile/src/features/addresses/presentation/screens/addresses_screen.dart';
import 'package:bakery_mobile/src/features/auth/domain/models/user.dart';
import 'package:bakery_mobile/src/features/blog/presentation/screens/blog_screen.dart';
import 'package:bakery_mobile/src/features/cart/domain/models/cart_item.dart';
import 'package:bakery_mobile/src/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:bakery_mobile/src/features/orders/domain/models/order.dart';
import 'package:bakery_mobile/src/features/orders/presentation/screens/order_detail_screen.dart';
import 'package:bakery_mobile/src/features/navigation/presentation/shell_clearance.dart';
import 'package:bakery_mobile/src/features/pages/presentation/screens/pages_screen.dart';
import 'package:bakery_mobile/src/features/profile/presentation/delete_account_keys.dart';
import 'package:bakery_mobile/src/features/profile/presentation/screens/delete_account_screen.dart';
import 'package:bakery_mobile/src/features/profile/presentation/widgets/profile_action_tile.dart';
import 'package:bakery_mobile/src/features/profile/presentation/widgets/profile_header_card.dart';
import 'package:bakery_mobile/src/features/profile/presentation/widgets/profile_order_card.dart';
import 'package:bakery_mobile/src/features/profile/presentation/widgets/profile_orders_header.dart';
import 'package:bakery_mobile/src/features/profile/presentation/widgets/profile_quick_actions_card.dart';
import 'package:bakery_mobile/src/features/profile/presentation/widgets/reorder_unavailable_items_sheet.dart';
import 'package:bakery_mobile/src/core/theme/app_radius.dart';
import 'package:bakery_mobile/src/core/theme/app_spacing.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _requestedInitialOrders = false;

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authViewModelProvider);
    final membership = ref.watch(membershipViewModelProvider);
    final orders = ref.watch(ordersViewModelProvider);
    final notifications = ref.watch(notificationsViewModelProvider);

    final user = auth.user;
    if (user == null) {
      _requestedInitialOrders = false;
      return Scaffold(
        appBar: AppBar(title: const Text('Hồ sơ')),
        body: const Center(child: Text('Vui lòng đăng nhập để xem hồ sơ.')),
      );
    }

    if (!_requestedInitialOrders &&
        !orders.isLoading &&
        orders.orders.isEmpty) {
      _requestedInitialOrders = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref.read(ordersViewModelProvider.notifier).loadMyOrders();
        ref.read(membershipViewModelProvider.notifier).load();
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hồ sơ'),
        actions: [
          IconButton(
            tooltip: 'Đăng xuất',
            onPressed: auth.isSubmitting
                ? null
                : ref.read(authViewModelProvider.notifier).logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          shellBottomClearance(context),
        ),
        children: [
          ProfileHeaderCard(
            name: user.name,
            email: user.email,
            phone: user.phone,
            level: user.memberLevel,
            points: user.points ?? 0,
            currentTierLabel: membership.benefits?.currentTier.label,
            discountPercent: membership.benefits?.currentTier.discountPercent,
            eligibilityMessage: membership.benefits?.eligibilityMessage,
            nextTierLabel: membership.benefits?.nextTier?.label,
            pointsNeeded: membership.benefits?.nextTier?.pointsNeeded,
            isSaving: auth.isSubmitting,
            onEdit: () => _openEditProfile(user),
          ),
          const Gap(AppSpacing.md),
          ProfileQuickActionsCard(
            unreadNotifications: notifications.unreadCount,
            onOpenNotifications: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const NotificationsScreen()),
              );
            },
            onOpenBlog: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const BlogScreen()));
            },
            onOpenPages: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const PagesScreen()));
            },
          ),
          const Gap(AppSpacing.md),
          // "Sổ địa chỉ" — only reachable while signed in, same guard as the
          // order history section below (the body early-returns for guests).
          Card(
            child: Column(
              children: [
                ProfileActionTile(
                  icon: Icons.location_on_outlined,
                  title: 'Sổ địa chỉ',
                  subtitle: 'Quản lý địa chỉ giao hàng đã lưu',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const AddressesScreen(),
                      ),
                    );
                  },
                ),
                ProfileActionTile(
                  key: DeleteAccountKeys.entry,
                  icon: Icons.person_remove_outlined,
                  title: 'Xóa tài khoản',
                  subtitle: 'Xóa vĩnh viễn tài khoản và dữ liệu cá nhân',
                  onTap: () {
                    ref.read(authViewModelProvider.notifier).clearError();
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const DeleteAccountScreen(),
                      ),
                    );
                  },
                  hideDivider: true,
                ),
              ],
            ),
          ),
          const Gap(AppSpacing.lg),
          ProfileOrdersHeader(
            onRefresh: orders.isLoading
                ? null
                : ref.read(ordersViewModelProvider.notifier).loadMyOrders,
          ),
          if (orders.isLoadingOrders && orders.orders.isEmpty) ...[
            const SkeletonOrderCardWidget(),
            const Gap(AppSpacing.md),
            const SkeletonOrderCardWidget(),
            const Gap(AppSpacing.md),
          ],
          if (orders.errorMessage != null)
            Text(
              orders.errorMessage!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          if (!orders.isLoading && orders.orders.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Column(
                  children: [
                    const Text('Chưa có đơn hàng'),
                    const Gap(AppSpacing.xs),
                    Text(
                      'Mua sắm ngay để xem lịch sử đơn hàng.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const Gap(AppSpacing.sm),
                    OutlinedButton(
                      onPressed: () => ref
                          .read(ordersViewModelProvider.notifier)
                          .loadMyOrders(),
                      child: const Text('Làm mới'),
                    ),
                  ],
                ),
              ),
            ),
          ...orders.orders.map(
            (order) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: ProfileOrderCard(
                order: order,
                pointsEarned: membership.benefits?.pointsFor(order.total),
                isPreparingReorder: orders.preparingReorderOrderId == order.id,
                onReorder: () => _prepareReorder(order),
                onOpenDetail: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          OrderDetailScreen(orderNumber: order.orderNumber),
                    ),
                  );
                },
              ),
            ),
          ),
          if (orders.hasMoreOrders)
            Center(
              child: TextButton(
                onPressed: orders.isLoadingMoreOrders
                    ? null
                    : ref.read(ordersViewModelProvider.notifier).loadMoreOrders,
                child: Text(
                  orders.isLoadingMoreOrders
                      ? 'Đang tải…'
                      : 'Xem thêm đơn hàng',
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _openEditProfile(User user) async {
    final nameCtrl = TextEditingController(text: user.name ?? '');
    final phoneCtrl = TextEditingController(text: user.phone ?? '');

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            MediaQuery.viewInsetsOf(sheetContext).bottom + AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Sửa hồ sơ',
                style: Theme.of(
                  sheetContext,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const Gap(AppSpacing.lg),
              AppTextInputWidget(
                controller: nameCtrl,
                labelText: 'Họ tên',
                textInputAction: TextInputAction.next,
                prefixIcon: const Icon(Icons.person_outline),
              ),
              const Gap(AppSpacing.md),
              AppTextInputWidget(
                controller: phoneCtrl,
                labelText: 'Số điện thoại',
                keyboardType: TextInputType.phone,
                prefixIcon: const Icon(Icons.phone_outlined),
              ),
              const Gap(AppSpacing.lg),
              FilledButton(
                onPressed: () async {
                  final ok = await ref
                      .read(authViewModelProvider.notifier)
                      .updateProfile(
                        name: nameCtrl.text.trim(),
                        phone: phoneCtrl.text.trim(),
                      );
                  if (!sheetContext.mounted) return;
                  if (ok) Navigator.of(sheetContext).pop();
                },
                child: const Text('Lưu hồ sơ'),
              ),
            ],
          ),
        );
      },
    );

    nameCtrl.dispose();
    phoneCtrl.dispose();
  }

  Future<void> _prepareReorder(Order order) async {
    final result = await ref
        .read(ordersViewModelProvider.notifier)
        .prepareReorder(order.id);
    if (!mounted || result == null) return;

    final cartItems = result.items
        .map(
          (item) => CartItem(
            productId: item.productId,
            variantId: item.variantId,
            variantName: item.variantName,
            name: item.variantName == null || item.variantName!.isEmpty
                ? item.name
                : '${item.name} (${item.variantName})',
            price: item.price,
            quantity: item.quantity,
            imageUrl: item.image,
          ),
        )
        .toList();

    ref.read(cartViewModelProvider.notifier).replaceItems(cartItems);

    final unavailableCount = result.unavailableItems.length;
    final message = cartItems.isEmpty
        ? 'Không thể đặt lại món nào từ đơn #${result.sourceOrderNumber}.'
        : unavailableCount > 0
        ? 'Đã chuẩn bị đặt lại đơn, có $unavailableCount món không khả dụng.'
        : 'Đã chuẩn bị đặt lại từ đơn #${result.sourceOrderNumber}.';

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));

    if (unavailableCount > 0) {
      await _showUnavailableReorderItems(result.unavailableItems);
    }
  }

  Future<void> _showUnavailableReorderItems(
    List<ReorderUnavailableItem> items,
  ) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => ReorderUnavailableItemsSheet(items: items),
    );
  }
}
