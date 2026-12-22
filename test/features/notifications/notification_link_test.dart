import 'package:bakery_mobile/src/features/navigation/presentation/controllers/main_tab_controller.dart';
import 'package:bakery_mobile/src/features/notifications/presentation/notification_link.dart';
import 'package:flutter_test/flutter_test.dart';

const _api = 'http://10.0.2.2:3000';

NotificationLink? _parse(String? raw) =>
    parseNotificationLink(raw, apiBaseUrl: _api);

void main() {
  group('parseNotificationLink', () {
    test('no link, a blank link or an unsafe scheme opens nothing', () {
      expect(_parse(null), isNull);
      expect(_parse('   '), isNull);
      expect(_parse('javascript:alert(1)'), isNull);
      expect(_parse('mailto:a@b.c'), isNull);
    });

    test('an order link from any of the shop\'s hosts opens the order', () {
      for (final raw in [
        'https://bakery.lehieu.dev/orders/BK1',
        'http://localhost:3000/orders/BK1',
        '$_api/orders/BK1',
        '/orders/BK1',
      ]) {
        expect(_parse(raw), const OrderLink('BK1'), reason: raw);
      }
    });

    test('a trailing slash and a query do not change the screen', () {
      expect(_parse('/orders/BK1/?from=mail'), const OrderLink('BK1'));
    });

    test('product, blog post and blog list open their screens', () {
      expect(
        _parse('/products/banh-kem-dau'),
        const ProductLink('banh-kem-dau'),
      );
      expect(
        _parse('/blog/cach-bao-quan'),
        const BlogPostLink('cach-bao-quan'),
      );
      expect(_parse('/blog'), const BlogListLink());
    });

    test('a built-in page slug opens that page', () {
      expect(_parse('/thanh-vien'), const InfoPageLink('thanh-vien'));
      expect(
        _parse('https://bakery.lehieu.dev/chinh-sach-doi-tra'),
        const InfoPageLink('chinh-sach-doi-tra'),
      );
    });

    test('search keeps its query; cart opens the cart', () {
      expect(_parse('/search?q=b%C3%A1nh%20kem'), const SearchLink('bánh kem'));
      expect(_parse('/search'), const SearchLink(''));
      expect(_parse('/cart'), const CartLink());
    });

    test('home and profile switch to their tab', () {
      expect(_parse('https://bakery.lehieu.dev'), const TabLink(MainTab.home));
      expect(_parse('/'), const TabLink(MainTab.home));
      expect(_parse('/profile'), const TabLink(MainTab.account));
    });

    test('another site opens in the browser', () {
      expect(
        _parse('https://facebook.com/orders/BK1'),
        ExternalLink(Uri.parse('https://facebook.com/orders/BK1')),
      );
    });

    test('a shop page the app has no screen for opens on the live site', () {
      expect(
        _parse('http://localhost:3000/categories/banh-kem?page=2'),
        ExternalLink(
          Uri.parse('https://bakery.lehieu.dev/categories/banh-kem?page=2'),
        ),
      );
    });
  });
}
