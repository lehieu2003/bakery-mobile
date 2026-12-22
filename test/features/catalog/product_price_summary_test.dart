import 'package:bakery_mobile/src/core/theme/app_theme.dart';
import 'package:bakery_mobile/src/features/catalog/presentation/widgets/product_detail/product_price_summary.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester tester, ProductPriceSummary summary) =>
    tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(body: summary),
      ),
    );

void main() {
  testWidgets('a plain product shows no box: its price is already above', (
    tester,
  ) async {
    await _pump(
      tester,
      const ProductPriceSummary(
        detailDiscount: null,
        originalPrice: null,
        currentPrice: 45000,
        hasVariants: false,
      ),
    );

    expect(find.text('Giá đang chọn'), findsNothing);
    expect(find.textContaining('Mã sản phẩm'), findsNothing);
    expect(find.byType(Container), findsNothing);
  });

  testWidgets('a product with sizes shows the price of the chosen one', (
    tester,
  ) async {
    await _pump(
      tester,
      const ProductPriceSummary(
        detailDiscount: null,
        originalPrice: null,
        currentPrice: 350000,
        hasVariants: true,
      ),
    );

    expect(find.text('Giá đang chọn'), findsOneWidget);
    expect(find.text('350.000 ₫'), findsOneWidget);
  });

  testWidgets('a discounted product shows the price before the discount', (
    tester,
  ) async {
    await _pump(
      tester,
      const ProductPriceSummary(
        detailDiscount: 20,
        originalPrice: 100000,
        currentPrice: 80000,
        hasVariants: false,
      ),
    );

    expect(find.text('Giá trước ưu đãi'), findsOneWidget);
    expect(find.text('-20%'), findsOneWidget);
    expect(find.text('Giá đang chọn'), findsNothing);
  });
}
