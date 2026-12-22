import 'package:flutter/material.dart';
import 'package:bakery_mobile/src/features/orders/domain/models/order.dart';
import 'package:bakery_mobile/src/shared/widgets/section_card_widget.dart';
import 'package:bakery_mobile/src/shared/widgets/info_row_widget.dart';

class OrderPaymentCard extends StatelessWidget {
  const OrderPaymentCard({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return SectionCardWidget(
      title: 'Thanh toán',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InfoRowWidget(
            label: 'Phương thức',
            value: _paymentMethodLabel(order.paymentMethod),
          ),
          InfoRowWidget(
            label: 'Trạng thái',
            value: _paymentStatusLabel(
              order.paymentStatus,
              order.paymentMethod,
              order.status,
            ),
          ),
        ],
      ),
    );
  }

  static String _paymentMethodLabel(String method) {
    switch (method.trim().toUpperCase()) {
      case 'COD':
        return 'COD (Thanh toán khi nhận hàng)';
      case 'BANK_TRANSFER':
        return 'Chuyển khoản ngân hàng';
      case 'MOMO':
        return 'Ví MoMo';
      case 'ZALOPAY':
        return 'Ví ZaloPay';
      case 'VNPAY':
        return 'VNPAY';
      default:
        return method;
    }
  }

  static String _paymentStatusLabel(
    String? status,
    String method,
    String orderStatus,
  ) {
    // Cancelled after paying: the shop still holds the money until an admin
    // refunds it (bakery-web marks the payment REFUNDED).
    if (orderStatus.trim().toUpperCase() == 'CANCELLED' &&
        status?.trim().toUpperCase() == 'PAID') {
      return 'Chờ hoàn tiền';
    }
    if (status == null || status.trim().isEmpty) {
      return method.trim().toUpperCase() == 'COD'
          ? 'Thanh toán khi nhận hàng'
          : 'Chưa có thông tin thanh toán';
    }
    switch (status.trim().toUpperCase()) {
      case 'PAID':
        return 'Đã thanh toán';
      case 'PENDING':
        return 'Chờ thanh toán';
      case 'FAILED':
        return 'Thanh toán thất bại';
      case 'REFUNDED':
        return 'Đã hoàn tiền';
      default:
        return status;
    }
  }
}
