import 'package:bakery_mobile/src/core/di/app_providers.dart';
import 'package:bakery_mobile/src/features/cart/domain/models/cart_item.dart';
import 'package:bakery_mobile/src/features/cart/presentation/controllers/cart_view_model.dart';
import 'package:bakery_mobile/src/features/catalog/domain/models/product.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

// Shaped like GET /api/public/products: the category carries no parentId, so
// the cart looks its root up in the category tree.
final _cake = Product.fromJson(const {
  'id': 'p-cake',
  'name': 'Bánh gato kem tươi',
  'slug': 'banh-gato-kem-tuoi',
  'price': 285000,
  'stock': 5,
  'variants': [
    {'id': 'v-24', 'name': '24cm (~18 người)', 'price': 495000},
  ],
  'categories': [
    {
      'category': {'id': 'c-birthday', 'slug': 'birthday-cakes'},
    },
  ],
});

final _flour = Product.fromJson(const {
  'id': 'p-flour',
  'name': 'Bột mì',
  'slug': 'bot-mi',
  'price': 18000,
  'stock': 5,
  'categories': [
    {
      'category': {
        'id': 'c-nl',
        'slug': 'nguyen-lieu-lam-banh',
        'parentId': 'c-dolambanh',
      },
    },
  ],
});

void main() {
  late ProviderContainer container;
  late CartViewModel cart;

  setUp(() async {
    container = ProviderContainer(
      overrides: [
        cartViewModelProvider.overrideWith(CartViewModel.new),
        categoryRootSlugsProvider.overrideWith(
          (ref) async => const {
            'c-birthday': 'birthday-cakes',
            'c-nl': 'do-lam-banh',
          },
        ),
      ],
    );
    addTearDown(container.dispose);
    await container.read(categoryRootSlugsProvider.future);
    cart = container.read(cartViewModelProvider.notifier);
  });

  List<CartItem> items() => container.read(cartViewModelProvider).items;

  group('order payload', () {
    test('sends the chosen size so the server prices and records it', () {
      cart.addProduct(_cake, variant: _cake.variants.single);

      final payload = items().single.toOrderItemPayload();
      expect(payload['variantId'], 'v-24');
      expect(payload['productId'], 'p-cake');
    });

    test('sends the cake message, trimmed', () {
      cart.addProduct(_cake, message: '  Chúc mừng sinh nhật Lan!  ');

      expect(
        items().single.toOrderItemPayload()['message'],
        'Chúc mừng sinh nhật Lan!',
      );
    });

    test('leaves out an empty message and a missing size', () {
      cart.addProduct(_cake, message: '   ');

      final payload = items().single.toOrderItemPayload();
      expect(payload.containsKey('message'), isFalse);
      expect(payload.containsKey('variantId'), isFalse);
    });
  });

  group('cart lines', () {
    test('the same cake with the same message adds up on one line', () {
      cart.addProduct(_cake, message: 'Lan');
      cart.addProduct(_cake, message: 'Lan');

      expect(items().single.quantity, 2);
    });

    test('different messages are different cakes', () {
      cart.addProduct(_cake, message: 'Lan');
      cart.addProduct(_cake, message: 'Minh');

      expect(items().map((i) => i.message), ['Lan', 'Minh']);
    });

    test('a quantity change keeps the message and size', () {
      cart.addProduct(_cake, variant: _cake.variants.single, message: 'Lan');
      cart.increase(items().single);

      expect(items().single.quantity, 2);
      expect(items().single.message, 'Lan');
      expect(items().single.variantId, 'v-24');
    });
  });

  group('made to order', () {
    test('cakes are made to order, ingredients are not', () {
      cart.addProduct(_cake);
      cart.addProduct(_flour);

      expect(items().map((i) => i.madeToOrder), [true, false]);
      expect(container.read(cartViewModelProvider).hasMadeToOrderItems, isTrue);
    });

    test('a cart of ingredients needs no pickup date', () {
      cart.addProduct(_flour);

      expect(
        container.read(cartViewModelProvider).hasMadeToOrderItems,
        isFalse,
      );
    });

    test('ingredients never carry a message', () {
      cart.addProduct(_flour, message: 'Lan');

      expect(items().single.message, isNull);
    });
  });
}
