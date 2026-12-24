import 'package:bakery_mobile/src/features/orders/data/datasources/order_api_service.dart';
import 'package:bakery_mobile/src/features/orders/domain/models/order.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_api_client.dart';

void main() {
  late FakeApiClient api;
  late OrderApiService service;

  setUp(() {
    api = FakeApiClient();
    api.stub(
      'POST',
      '/api/orders',
      (_) => {
        'order': {
          'id': 'o-1',
          'orderNumber': 'BK1',
          'status': 'PENDING',
          'total': 50000,
          'createdAt': '2026-12-24T03:00:00.000Z',
          'orderItems': const [],
        },
      },
    );
    service = OrderApiService(api);
  });

  Future<Map<String, dynamic>> send({DateTime? pickupDate}) async {
    await service.createOrder(
      customerName: 'Lan',
      customerPhone: '0901234567',
      paymentMethod: 'COD',
      deliveryMethod: DeliveryMethod.pickup,
      items: const [],
      idempotencyKey: 'k',
      pickupDate: pickupDate,
    );
    return api.callsTo('POST', '/api/orders').single.body!
        as Map<String, dynamic>;
  }

  test('sends the pickup day as YYYY-MM-DD, like the web checkout', () async {
    final body = await send(pickupDate: DateTime(2026, 12, 5, 18, 30));

    expect(body['pickupDate'], '2026-12-05');
  });

  test('leaves pickupDate out when none was chosen', () async {
    final body = await send();

    expect(body.containsKey('pickupDate'), isFalse);
  });
}
