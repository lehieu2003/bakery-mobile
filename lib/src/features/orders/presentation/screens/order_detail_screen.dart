import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import 'package:bakery_mobile/src/core/di/data_providers.dart';
import 'package:bakery_mobile/src/core/network/api_exception.dart';
import 'package:bakery_mobile/src/features/orders/domain/models/order.dart';
import 'package:bakery_mobile/src/shared/widgets/loading_widget.dart';
import 'package:bakery_mobile/src/shared/widgets/error_retry_widget.dart';
import 'package:bakery_mobile/src/core/theme/app_spacing.dart';
import 'package:bakery_mobile/src/shared/utils/error_message.dart';
import 'package:bakery_mobile/src/features/orders/presentation/widgets/order_detail/order_header_card.dart';
import 'package:bakery_mobile/src/features/orders/presentation/widgets/order_detail/order_items_card.dart';
import 'package:bakery_mobile/src/features/orders/presentation/widgets/order_detail/order_summary_card.dart';
import 'package:bakery_mobile/src/features/orders/presentation/widgets/order_detail/order_payment_card.dart';
import 'package:bakery_mobile/src/features/orders/presentation/widgets/order_detail/order_pickup_card.dart';

class OrderDetailScreen extends ConsumerStatefulWidget {
  const OrderDetailScreen({super.key, required this.orderNumber});

  final String orderNumber;

  @override
  ConsumerState<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends ConsumerState<OrderDetailScreen> {
  Order? _order;
  bool _isLoading = true;
  bool _notFound = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadOrder();
  }

  Future<void> _loadOrder() async {
    setState(() {
      _isLoading = true;
      _notFound = false;
      _errorMessage = null;
    });

    try {
      final order = await ref
          .read(orderRepositoryProvider)
          .getOrder(widget.orderNumber);
      if (!mounted) return;
      setState(() {
        _order = order;
        _isLoading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _notFound = error.statusCode == 404;
        _errorMessage = error.message;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = userErrorMessage(error);
      });
    }
  }

  void _goBack() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chi tiết đơn hàng')),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_isLoading) {
      return const LoadingWidget();
    }

    if (_notFound) {
      return ErrorRetryWidget(
        icon: Icons.search_off_outlined,
        title: 'Không tìm thấy đơn hàng',
        message:
            'Đơn hàng #${widget.orderNumber} không tồn tại hoặc không '
            'thuộc về tài khoản của bạn.',
        onRetry: _loadOrder,
        secondaryAction: OutlinedButton(
          onPressed: _goBack,
          child: const Text('Quay lại'),
        ),
      );
    }

    if (_order == null) {
      return ErrorRetryWidget(
        icon: Icons.error_outline,
        title: 'Không thể tải đơn hàng',
        message: _errorMessage ?? 'Đã có lỗi xảy ra. Vui lòng thử lại.',
        onRetry: _loadOrder,
        secondaryAction: OutlinedButton(
          onPressed: _goBack,
          child: const Text('Quay lại'),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadOrder,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          OrderHeaderCard(order: _order!),
          const Gap(AppSpacing.md),
          OrderItemsCard(items: _order!.orderItems),
          const Gap(AppSpacing.md),
          OrderSummaryCard(order: _order!),
          const Gap(AppSpacing.md),
          OrderPaymentCard(order: _order!),
          if (_hasPickupInfo) ...[
            const Gap(AppSpacing.md),
            OrderPickupCard(order: _order!),
          ],
        ],
      ),
    );
  }

  bool get _hasPickupInfo =>
      _order?.pickupDate != null ||
      (_order?.customerAddress?.trim().isNotEmpty ?? false);
}
