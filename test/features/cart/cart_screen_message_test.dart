import 'package:bakery_mobile/src/core/di/app_providers.dart';
import 'package:bakery_mobile/src/features/cart/domain/models/cart_item.dart';
import 'package:bakery_mobile/src/features/cart/presentation/controllers/cart_view_model.dart';
import 'package:bakery_mobile/src/features/cart/presentation/screens/cart_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_api_client.dart';
import '../../helpers/pump_app.dart';

class _CakeCart extends CartViewModel {
  @override
  CartState build() => const CartState(
    items: [
      CartItem(
        productId: 'p-cake',
        name: 'Bánh gato kem tươi (24cm)',
        price: 495000,
        quantity: 1,
        variantId: 'v-24',
        variantName: '24cm',
        message: 'Chúc mừng sinh nhật Lan!',
        madeToOrder: true,
      ),
    ],
  );
}

void main() {
  testWidgets('the cart shows what will be written on the cake', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const CartScreen(),
      api: FakeApiClient(),
      extra: [cartViewModelProvider.overrideWith(_CakeCart.new)],
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Chữ trên bánh: “Chúc mừng sinh nhật Lan!”'),
      findsOneWidget,
    );
  });
}
