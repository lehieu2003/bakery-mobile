import 'package:bakery_mobile/src/features/orders/domain/models/order.dart';
import 'package:bakery_mobile/src/features/orders/data/datasources/order_api_service.dart';

/// Orders per page of the customer's history; bakery-web caps it at 50.
const int myOrdersPageSize = 20;

class OrderRepository {
  OrderRepository(this._orderApiService);

  final OrderApiService _orderApiService;

  Future<({List<Order> orders, bool hasMore})> getMyOrders({
    int page = 1,
    int limit = myOrdersPageSize,
  }) async {
    final result = await _orderApiService.getMyOrders(page: page, limit: limit);
    return (
      orders: result.orders.map((e) => e.toDomain()).toList(),
      hasMore: result.hasMore,
    );
  }

  /// Fetches a single order by its order number.
  /// Throws [ApiException] (statusCode 404) when the order does not exist
  /// or does not belong to the signed-in user.
  Future<Order> getOrder(String orderNumber) async {
    return (await _orderApiService.getOrder(orderNumber)).toDomain();
  }

  Future<CreateOrderResult> createOrder({
    required String customerName,
    required String customerPhone,
    String? customerEmail,
    String? customerAddress,
    String? addressId,
    required String paymentMethod,
    required DeliveryMethod deliveryMethod,
    List<String> incentiveCodes = const [],
    required List<Map<String, dynamic>> items,
    required String idempotencyKey,
    DateTime? pickupDate,
  }) async {
    final result = await _orderApiService.createOrder(
      customerName: customerName,
      customerPhone: customerPhone,
      customerEmail: customerEmail,
      customerAddress: customerAddress,
      addressId: addressId,
      paymentMethod: paymentMethod,
      deliveryMethod: deliveryMethod,
      incentiveCodes: incentiveCodes,
      items: items,
      idempotencyKey: idempotencyKey,
      pickupDate: pickupDate,
    );
    return result.toDomain();
  }

  Future<PreviewIncentiveResult> previewIncentives({
    required DeliveryMethod deliveryMethod,
    required List<String> incentiveCodes,
    required List<Map<String, dynamic>> items,
  }) async {
    final result = await _orderApiService.previewIncentives(
      deliveryMethod: deliveryMethod,
      incentiveCodes: incentiveCodes,
      items: items,
    );
    return result.toDomain();
  }

  Future<List<AvailableIncentive>> getAvailableIncentives({
    required double subtotal,
    required List<Map<String, dynamic>> cart,
  }) async {
    return (await _orderApiService.getAvailableIncentives(
      subtotal: subtotal,
      cart: cart,
    )).map((e) => e.toDomain()).toList();
  }

  Future<PrepareReorderResult> prepareReorder(String orderId) async {
    return (await _orderApiService.prepareReorder(orderId)).toDomain();
  }
}
