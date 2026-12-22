import 'package:bakery_mobile/src/core/theme/app_theme.dart';
import 'package:bakery_mobile/src/features/orders/domain/models/order.dart';
import 'package:bakery_mobile/src/features/profile/presentation/widgets/profile_header_card.dart';
import 'package:bakery_mobile/src/features/profile/presentation/widgets/profile_order_card.dart';
import 'package:bakery_mobile/src/shared/widgets/app_network_image_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester tester, Widget child, {double textScale = 1}) =>
    tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
          child: Scaffold(body: SingleChildScrollView(child: child)),
        ),
      ),
    );

ProfileHeaderCard _header({String? message, int? pointsNeeded}) =>
    ProfileHeaderCard(
      name: 'Linh Nguyen',
      email: 'linh@email.com',
      points: 420,
      isSaving: false,
      onEdit: () {},
      currentTierLabel: 'Bạc',
      discountPercent: 3,
      eligibilityMessage: message,
      nextTierLabel: 'Vàng',
      pointsNeeded: pointsNeeded,
    );

Order _order() => Order.fromJson({
  'id': 'o1',
  'orderNumber': 'BK261024589G',
  'status': 'CONFIRMED',
  'total': 878850,
  'createdAt': '2026-10-24T03:49:00.000Z',
  'orderItems': [
    {
      'name': 'Tiramisu',
      'price': 45000,
      'quantity': 21,
      'product': {
        'images': [
          {'url': 'https://cdn.example.com/tiramisu.jpg', 'isPrimary': true},
        ],
      },
    },
  ],
});

void main() {
  group('membership card', () {
    testWidgets('says how far the next tier is once, not twice', (
      tester,
    ) async {
      await _pump(
        tester,
        _header(
          message: 'Cần thêm 120 điểm để lên hạng Vàng.',
          pointsNeeded: 120,
        ),
      );

      expect(find.textContaining('Cần thêm'), findsOneWidget);
    });

    testWidgets('never asks for 0 more points', (tester) async {
      await _pump(tester, _header(pointsNeeded: 0));

      expect(find.textContaining('Cần thêm 0'), findsNothing);
    });

    testWidgets('without a server message it still shows the distance', (
      tester,
    ) async {
      await _pump(tester, _header(pointsNeeded: 80));

      expect(find.text('Cần thêm 80 điểm để lên hạng Vàng'), findsOneWidget);
    });
  });

  group('order card', () {
    testWidgets('shows the first product photo, not a code fragment', (
      tester,
    ) async {
      await _pump(
        tester,
        ProfileOrderCard(
          order: _order(),
          pointsEarned: 87,
          isPreparingReorder: false,
          onReorder: () {},
          onOpenDetail: () {},
        ),
      );

      expect(find.text('89G'), findsNothing);
      final image = tester.widget<AppNetworkImageWidget>(
        find.byType(AppNetworkImageWidget),
      );
      expect(image.url, 'https://cdn.example.com/tiramisu.jpg');
    });

    testWidgets('keeps the whole order number readable at large text', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(412 * 3, 915 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      await _pump(
        tester,
        ProfileOrderCard(
          order: _order(),
          pointsEarned: 87,
          isPreparingReorder: false,
          onReorder: () {},
          onOpenDetail: () {},
        ),
        textScale: 1.3,
      );

      final number = tester.renderObject<RenderParagraph>(
        find.text('#BK261024589G'),
      );
      expect(number.didExceedMaxLines, isFalse);
    });
  });
}
