import 'package:bakery_mobile/src/core/di/app_providers.dart';
import 'package:bakery_mobile/src/features/navigation/presentation/controllers/main_tab_controller.dart';
import 'package:bakery_mobile/src/features/notifications/presentation/notifications_keys.dart';
import 'package:bakery_mobile/src/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:bakery_mobile/src/features/orders/presentation/screens/order_detail_screen.dart';
import 'package:bakery_mobile/src/shared/widgets/error_retry_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_api_client.dart';
import '../../helpers/fixture.dart';
import '../../helpers/pump_app.dart';

const _path = '/api/notifications';
const _success = 'notifications/notifications_success.json';
const _empty = 'notifications/notifications_empty.json';

List<String> _fixtureIds() =>
    ((fixtureJson(_success)['data'] as Map)['notifications'] as List)
        .map((j) => (j as Map)['id'] as String)
        .toList();

/// The notification list holding one unread notification linking to [link].
Map<String, Object?> _listWith(String id, String? link) => {
  'notifications': [
    {
      'id': id,
      'title': 'Tiêu đề',
      'content': 'Nội dung',
      'linkUrl': link,
      'isRead': false,
      'readAt': null,
      'createdAt': '2026-12-01T02:00:00.000Z',
    },
  ],
  'pagination': {'page': 1, 'limit': 10, 'total': 1},
};

void main() {
  late FakeApiClient api;

  setUp(() => api = FakeApiClient());

  testWidgets('loading shows the skeleton', (tester) async {
    api.stubFixture('GET', _path, _success);
    final gate = api.hold('GET', _path);

    await pumpApp(tester, const NotificationsScreen(), api: api);
    await tester.pump(); // post-frame load() starts

    expect(find.byKey(NotificationsKeys.loading), findsOneWidget);
    expect(find.byKey(NotificationsKeys.empty), findsNothing);

    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(NotificationsKeys.loading), findsNothing);
  });

  testWidgets('data shows one tile per notification', (tester) async {
    api.stubFixture('GET', _path, _success);

    await pumpApp(tester, const NotificationsScreen(), api: api);
    await tester.pumpAndSettle();

    for (final id in _fixtureIds()) {
      expect(find.byKey(NotificationsKeys.item(id)), findsOneWidget);
    }
    expect(find.byKey(NotificationsKeys.empty), findsNothing);
    expect(find.byKey(NotificationsKeys.error), findsNothing);
  });

  testWidgets('empty shows the empty state only', (tester) async {
    api.stubFixture('GET', _path, _empty);

    await pumpApp(tester, const NotificationsScreen(), api: api);
    await tester.pumpAndSettle();

    expect(find.byKey(NotificationsKeys.empty), findsOneWidget);
    expect(find.byKey(NotificationsKeys.error), findsNothing);
    expect(find.byKey(NotificationsKeys.loadMore), findsNothing);
  });

  testWidgets('error shows retry (not the empty state); retry reloads', (
    tester,
  ) async {
    api.stubError('GET', _path);

    await pumpApp(tester, const NotificationsScreen(), api: api);
    await tester.pumpAndSettle();

    expect(find.byKey(NotificationsKeys.error), findsOneWidget);
    expect(find.byKey(NotificationsKeys.empty), findsNothing);

    api.stubFixture('GET', _path, _success);
    await tester.tap(
      find.descendant(
        of: find.byKey(NotificationsKeys.error),
        matching: find.byKey(ErrorRetryWidget.retryButtonKey),
      ),
    );
    await tester.pumpAndSettle();

    expect(api.callsTo('GET', _path), hasLength(2));
    expect(
      find.byKey(NotificationsKeys.item(_fixtureIds().first)),
      findsOneWidget,
    );
    expect(find.byKey(NotificationsKeys.error), findsNothing);
  });

  testWidgets('"Load more" fetches the next page', (tester) async {
    api.stubFixture('GET', _path, _success);

    await pumpApp(tester, const NotificationsScreen(), api: api);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(NotificationsKeys.loadMore));
    await tester.tap(find.byKey(NotificationsKeys.loadMore));
    await tester.pumpAndSettle();

    expect(api.callsTo('GET', _path).last.query?['page'], 2);
  });

  testWidgets('guest sees the sign-in prompt and no request is made', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const NotificationsScreen(),
      api: api,
      signedIn: false,
    );
    await tester.pumpAndSettle();

    expect(find.byType(ListView), findsNothing);
    expect(api.calls, isEmpty);
  });

  group('tapping a notification', () {
    late List<Uri> opened;

    setUp(() {
      opened = [];
      api.stub('POST', '/api/notifications/n-1/read', (_) => {});
    });

    Future<void> pumpList(WidgetTester tester, String? link) async {
      api.stub('GET', _path, (_) => _listWith('n-1', link));
      await pumpApp(
        tester,
        const NotificationsScreen(),
        api: api,
        extra: [
          externalUrlOpenerProvider.overrideWithValue((uri) async {
            opened.add(uri);
            return true;
          }),
        ],
      );
      await tester.pumpAndSettle();
    }

    Future<void> tapItem(WidgetTester tester) async {
      await tester.tap(find.byKey(NotificationsKeys.item('n-1')));
      // The opened screen loads data the test does not stub.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }

    testWidgets('an order link marks it read and opens the order', (
      tester,
    ) async {
      await pumpList(tester, 'https://bakery.lehieu.dev/orders/BK1');

      await tapItem(tester);

      expect(api.callsTo('POST', '/api/notifications/n-1/read'), hasLength(1));
      final order = tester.widget<OrderDetailScreen>(
        find.byType(OrderDetailScreen),
      );
      expect(order.orderNumber, 'BK1');
      expect(opened, isEmpty);
    });

    testWidgets('no link only marks it read', (tester) async {
      await pumpList(tester, null);

      await tapItem(tester);

      expect(api.callsTo('POST', '/api/notifications/n-1/read'), hasLength(1));
      expect(find.byType(NotificationsScreen), findsOneWidget);
      expect(find.byKey(NotificationsKeys.markRead('n-1')), findsNothing);
      expect(opened, isEmpty);
    });

    testWidgets('another site opens in the browser', (tester) async {
      await pumpList(tester, 'https://facebook.com/tiembanh');

      await tapItem(tester);

      expect(opened, [Uri.parse('https://facebook.com/tiembanh')]);
    });

    testWidgets('the profile link goes back to the account tab', (
      tester,
    ) async {
      await pumpList(tester, '/profile');
      final container = ProviderScope.containerOf(
        tester.element(find.byType(NotificationsScreen)),
      );
      // The shell keeps the tab alive in the app; here the test does.
      final tab = container.listen(mainTabProvider, (_, _) {});
      addTearDown(tab.close);

      await tapItem(tester);

      expect(tab.read(), MainTab.account);
    });

    testWidgets('a read notification is not marked again', (tester) async {
      api.stub('GET', _path, (_) {
        final list = _listWith('n-1', null);
        ((list['notifications'] as List).first as Map)['isRead'] = true;
        return list;
      });
      await pumpApp(tester, const NotificationsScreen(), api: api);
      await tester.pumpAndSettle();

      await tapItem(tester);

      expect(api.callsTo('POST', '/api/notifications/n-1/read'), isEmpty);
    });
  });
}
