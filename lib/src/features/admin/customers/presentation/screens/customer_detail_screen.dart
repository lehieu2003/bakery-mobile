import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import 'package:bakery_mobile/src/core/theme/app_spacing.dart';
import 'package:bakery_mobile/src/features/admin/customers/presentation/controllers/customer_detail_view_model.dart';
import 'package:bakery_mobile/src/shared/widgets/error_retry_widget.dart';
import 'package:bakery_mobile/src/shared/widgets/loading_widget.dart';
import 'package:bakery_mobile/src/features/admin/customers/presentation/widgets/customer_detail/customer_header_card.dart';
import 'package:bakery_mobile/src/features/admin/customers/presentation/widgets/customer_detail/customer_stats_row.dart';
import 'package:bakery_mobile/src/features/admin/customers/presentation/widgets/customer_detail/customer_recent_orders_card.dart';
import 'package:bakery_mobile/src/features/admin/customers/presentation/widgets/customer_detail/customer_recent_payments_card.dart';
import 'package:bakery_mobile/src/features/admin/customers/presentation/widgets/customer_detail/customer_recent_notifications_card.dart';

/// Admin customer detail (section "Khách hàng"): identity header, the 3
/// stat cards (orders / lifetime spend / points), and the recent orders,
/// payments and notifications with their read/unread summary. The 'Chỉnh
/// sửa' button opens the edit bottom sheet (Task 4).
class CustomerDetailScreen extends ConsumerStatefulWidget {
  const CustomerDetailScreen({super.key, required this.customerId});

  final String customerId;

  @override
  ConsumerState<CustomerDetailScreen> createState() =>
      _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends ConsumerState<CustomerDetailScreen> {
  CustomerDetailViewModel get _vm =>
      ref.read(customerDetailViewModelProvider(widget.customerId).notifier);

  @override
  void initState() {
    super.initState();
    Future.microtask(_vm.load);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(customerDetailViewModelProvider(widget.customerId));
    final detail = state.detail;

    return Scaffold(
      appBar: AppBar(title: const Text('Chi tiết khách hàng')),
      body: detail == null
          ? state.error != null
                ? ErrorRetryWidget(message: state.error!, onRetry: _vm.retry)
                : const LoadingWidget()
          : RefreshIndicator(
              onRefresh: _vm.load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.x3l,
                ),
                children: [
                  CustomerHeaderCard(detail: detail, isSaving: state.isSaving),
                  const Gap(AppSpacing.md),
                  CustomerStatsRow(detail: detail),
                  CustomerRecentOrdersCard(orders: detail.recentOrders),
                  CustomerRecentPaymentsCard(payments: detail.recentPayments),
                  CustomerRecentNotificationsCard(
                    notifications: detail.recentNotifications,
                    summary: detail.notificationSummary,
                  ),
                ],
              ),
            ),
    );
  }
}
