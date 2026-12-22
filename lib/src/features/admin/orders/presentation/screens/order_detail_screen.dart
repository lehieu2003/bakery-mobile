import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import 'package:bakery_mobile/src/core/di/app_providers.dart';
import 'package:bakery_mobile/src/features/admin/orders/domain/models/admin_order.dart';
import 'package:bakery_mobile/src/features/admin/orders/presentation/controllers/order_detail_view_model.dart';
import 'package:bakery_mobile/src/features/admin/orders/presentation/widgets/audit_log_list.dart';
import 'package:bakery_mobile/src/features/admin/orders/presentation/widgets/invoice_pdf.dart';
import 'package:bakery_mobile/src/features/admin/orders/presentation/widgets/order_detail/admin_order_section_margin.dart';
import 'package:bakery_mobile/src/features/admin/orders/presentation/widgets/order_detail/admin_order_header.dart';
import 'package:bakery_mobile/src/features/admin/orders/presentation/widgets/order_detail/admin_order_status_section.dart';
import 'package:bakery_mobile/src/features/admin/orders/presentation/widgets/order_detail/admin_order_customer_card.dart';
import 'package:bakery_mobile/src/features/admin/orders/presentation/widgets/order_detail/admin_order_payment_card.dart';
import 'package:bakery_mobile/src/features/admin/orders/presentation/widgets/order_detail/admin_order_items_card.dart';
import 'package:bakery_mobile/src/features/admin/orders/presentation/widgets/order_detail/admin_order_totals_card.dart';
import 'package:bakery_mobile/src/features/admin/orders/presentation/widgets/order_detail/admin_order_investigation_card.dart';
import 'package:bakery_mobile/src/features/admin/orders/presentation/widgets/order_detail/cancel_order_reason_sheet.dart';
import 'package:bakery_mobile/src/features/admin/orders/presentation/widgets/order_detail/refund_order_sheet.dart';
import 'package:bakery_mobile/src/shared/utils/order_status_display.dart';
import 'package:bakery_mobile/src/shared/widgets/loading_widget.dart';
import 'package:bakery_mobile/src/shared/widgets/error_retry_widget.dart';
import 'package:bakery_mobile/src/shared/widgets/section_card_widget.dart';
import 'package:bakery_mobile/src/core/theme/app_spacing.dart';

/// Admin order detail: customer, payment, items, totals, status transitions
/// (cancel requires a reason), audit trail, payment investigation and the
/// printable / shareable invoice.
class OrderDetailScreen extends ConsumerStatefulWidget {
  const OrderDetailScreen({super.key, required this.orderNumber});

  final String orderNumber;

  @override
  ConsumerState<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends ConsumerState<OrderDetailScreen> {
  OrderDetailViewModel get _vm =>
      ref.read(orderDetailViewModelProvider(widget.orderNumber).notifier);

  @override
  void initState() {
    super.initState();
    Future.microtask(_vm.load);
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _changeStatus(String next) async {
    String? notes;
    if (next == 'CANCELLED') {
      final order = ref
          .read(orderDetailViewModelProvider(widget.orderNumber))
          .order;
      final payment = order?.payment;
      notes = await showModalBottomSheet<String>(
        context: context,
        isScrollControlled: true,
        builder: (_) => CancelOrderReasonSheet(
          paidVia: payment?.status == 'PAID' ? payment!.provider : null,
        ),
      );
      if (notes == null) return;
    }
    final ok = await _vm.updateStatus(next, notes: notes);
    if (!mounted) return;
    final state = ref.read(orderDetailViewModelProvider(widget.orderNumber));
    if (ok) {
      final updated = state.order;
      if (updated != null) {
        ref.read(ordersAdminViewModelProvider.notifier).replaceOrder(updated);
      }
      _snack('Đã chuyển sang "${orderStatusLabel(next)}"');
    } else if (state.updateError != null) {
      _snack(state.updateError!);
    }
  }

  Future<void> _markRefunded() async {
    final note = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const RefundOrderSheet(),
    );
    if (note == null) return;
    final ok = await _vm.markRefunded(note: note.isEmpty ? null : note);
    if (!mounted) return;
    final state = ref.read(orderDetailViewModelProvider(widget.orderNumber));
    if (ok) {
      final updated = state.order;
      if (updated != null) {
        ref.read(ordersAdminViewModelProvider.notifier).replaceOrder(updated);
      }
      _snack('Đã ghi nhận hoàn tiền');
    } else if (state.updateError != null) {
      _snack(state.updateError!);
    }
  }

  Future<void> _openInvoiceMenu(AdminOrder order) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.print_outlined),
              title: const Text('In hoá đơn'),
              onTap: () => Navigator.pop(sheetContext, 'print'),
            ),
            ListTile(
              leading: const Icon(Icons.ios_share),
              title: const Text('Chia sẻ PDF'),
              onTap: () => Navigator.pop(sheetContext, 'share'),
            ),
          ],
        ),
      ),
    );
    if (action == null) return;
    try {
      if (action == 'print') {
        await Printing.layoutPdf(
          name: 'invoice_${order.orderNumber}',
          onLayout: (_) => buildInvoicePdf(order),
        );
      } else {
        final bytes = await buildInvoicePdf(order);
        final dir = await getTemporaryDirectory();
        final file = File('${dir.path}/invoice_${order.orderNumber}.pdf');
        await file.writeAsBytes(bytes);
        await SharePlus.instance.share(
          ShareParams(files: [XFile(file.path, mimeType: 'application/pdf')]),
        );
      }
    } catch (error) {
      if (mounted) _snack('Không thể tạo hoá đơn: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(orderDetailViewModelProvider(widget.orderNumber));
    final order = state.order;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.orderNumber),
        actions: [
          if (order != null)
            IconButton(
              tooltip: 'Hoá đơn',
              icon: const Icon(Icons.print),
              onPressed: () => _openInvoiceMenu(order),
            ),
        ],
      ),
      body: _buildBody(state),
    );
  }

  Widget _buildBody(OrderDetailState state) {
    final order = state.order;
    if (order == null) {
      if (state.error != null) {
        return ErrorRetryWidget(message: state.error!, onRetry: _vm.load);
      }
      return const LoadingWidget();
    }

    return RefreshIndicator(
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
          AdminOrderHeader(order: order),
          const Gap(AppSpacing.md),
          AdminOrderStatusSection(
            order: order,
            isUpdating: state.isUpdating,
            onSelect: _changeStatus,
          ),
          AdminOrderCustomerCard(order: order),
          AdminOrderPaymentCard(
            order: order,
            isUpdating: state.isUpdating,
            onMarkRefunded: _markRefunded,
          ),
          AdminOrderItemsCard(order: order),
          AdminOrderTotalsCard(order: order),
          SectionCardWidget(
            margin: adminOrderSectionMargin,

            title: 'Nhật ký',
            child: state.audit == null
                ? const Padding(
                    padding: EdgeInsets.all(AppSpacing.sm),
                    child: LoadingWidget(),
                  )
                : AuditLogList(logs: state.audit!),
          ),
          AdminOrderInvestigationCard(
            state: state,
            onExpand: () {
              if (state.investigation == null) _vm.loadInvestigation();
            },
            onRetry: _vm.loadInvestigation,
          ),
        ],
      ),
    );
  }
}
