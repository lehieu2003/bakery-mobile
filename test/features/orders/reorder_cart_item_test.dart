import 'package:bakery_mobile/src/features/cart/domain/models/cart_item.dart';
import 'package:bakery_mobile/src/features/orders/domain/models/order.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a reordered cake keeps its size and asks for a pickup day', () {
    final item = CartItem.fromReorder(
      const ReorderPreparedItem(
        productId: 'p-cake',
        variantId: 'v-24',
        variantName: '24cm',
        name: 'Bánh gato kem tươi',
        price: 495000,
        quantity: 1,
        image: '/images/cake.jpg',
        type: 'cake',
      ),
    );

    expect(item.variantId, 'v-24');
    expect(item.name, 'Bánh gato kem tươi (24cm)');
    expect(item.madeToOrder, isTrue);
    expect(item.message, isNull);
  });

  test('reordered ingredients are not made to order', () {
    final item = CartItem.fromReorder(
      const ReorderPreparedItem(
        productId: 'p-flour',
        name: 'Bột mì',
        price: 18000,
        quantity: 2,
        image: '',
        type: 'ingredient',
      ),
    );

    expect(item.name, 'Bột mì');
    expect(item.madeToOrder, isFalse);
  });
}
