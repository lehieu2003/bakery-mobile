import 'package:bakery_mobile/src/core/di/app_providers.dart';
import 'package:bakery_mobile/src/features/catalog/presentation/screens/product_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_api_client.dart';
import '../../helpers/pump_app.dart';

// Trimmed GET /api/public/products/:slug: the detail sends the whole category
// row, parentId included.
Map<String, dynamic> _product({
  required String slug,
  required String categorySlug,
}) => {
  'product': {
    'id': 'p-$slug',
    'name': slug == 'banh-gato' ? 'Bánh gato kem tươi' : 'Bột mì',
    'slug': slug,
    'price': '285000',
    'stock': 5,
    'images': const [],
    'variants': const [],
    'categories': [
      {
        'category': {
          'id': 'c-$categorySlug',
          'name': 'x',
          'slug': categorySlug,
          'parentId': null,
        },
      },
    ],
  },
};

void main() {
  late FakeApiClient api;

  setUp(() {
    api = FakeApiClient()
      ..stub(
        'GET',
        '/api/public/products/banh-gato',
        (_) => _product(slug: 'banh-gato', categorySlug: 'birthday-cakes'),
      )
      ..stub(
        'GET',
        '/api/public/products/bot-mi',
        (_) => _product(slug: 'bot-mi', categorySlug: 'do-lam-banh'),
      );
  });

  Future<ProviderContainer> pumpDetail(WidgetTester tester, String slug) async {
    await pumpApp(tester, ProductDetailScreen(productIdOrSlug: slug), api: api);
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(
      tester.element(find.byType(ProductDetailScreen)),
    );
  }

  Future<void> addToCart(WidgetTester tester) async {
    await tester.tap(find.text('Thêm vào giỏ'));
    await tester.pump();
  }

  testWidgets('a cake takes a message that goes into the cart', (tester) async {
    final container = await pumpDetail(tester, 'banh-gato');

    final field = find.widgetWithText(TextField, 'Viết chữ lên bánh');
    await tester.scrollUntilVisible(
      field,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(field, 'Chúc mừng sinh nhật Lan!');
    await addToCart(tester);

    final item = container.read(cartViewModelProvider).items.single;
    expect(item.message, 'Chúc mừng sinh nhật Lan!');
    expect(item.madeToOrder, isTrue);
  });

  testWidgets('the message is capped at 40 characters', (tester) async {
    await pumpDetail(tester, 'banh-gato');

    final field = find.widgetWithText(TextField, 'Viết chữ lên bánh');
    await tester.scrollUntilVisible(
      field,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.widget<TextField>(field).maxLength, 40);
  });

  testWidgets('ingredients ask for no message', (tester) async {
    final container = await pumpDetail(tester, 'bot-mi');

    expect(find.text('Viết chữ lên bánh'), findsNothing);
    await addToCart(tester);

    final item = container.read(cartViewModelProvider).items.single;
    expect(item.message, isNull);
    expect(item.madeToOrder, isFalse);
  });
}
