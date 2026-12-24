import 'package:bakery_mobile/src/features/navigation/presentation/router/app_redirect.dart';
import 'package:bakery_mobile/src/features/navigation/presentation/router/app_routes.dart';
import 'package:flutter_test/flutter_test.dart';

const _customer = GateSnapshot(
  ready: true,
  blocked: false,
  isAuthenticated: true,
  isAdmin: false,
  hasSeenOnboarding: true,
);

void main() {
  group('appRedirect', () {
    test('everything waits on the splash until startup is done', () {
      const loading = GateSnapshot(
        ready: false,
        blocked: false,
        isAuthenticated: true,
        isAdmin: false,
        hasSeenOnboarding: true,
      );
      expect(appRedirect(loading, AppRoutes.home), AppRoutes.splash);
      // Another screen waits too, and is opened once started (see below).
      expect(
        appRedirect(loading, AppRoutes.product('x')),
        '/splash?from=%2Fproducts%2Fx',
      );
      expect(appRedirect(loading, AppRoutes.splash), isNull);
    });

    test('a blocked app shows only the blocked screen, admins included', () {
      final blocked = _customer.copyWith(blocked: true);
      expect(appRedirect(blocked, AppRoutes.home), AppRoutes.blocked);
      expect(appRedirect(blocked, AppRoutes.blocked), isNull);
      expect(
        appRedirect(blocked.copyWith(isAdmin: true), AppRoutes.admin),
        '/blocked?from=%2Fadmin%2Fdashboard',
      );
    });

    test('once unblocked, the blocked screen leaves for the right start', () {
      expect(appRedirect(_customer, AppRoutes.blocked), AppRoutes.home);
    });

    test('an admin lands in the admin area, never on customer tabs', () {
      final admin = _customer.copyWith(isAdmin: true, hasSeenOnboarding: false);
      expect(appRedirect(admin, AppRoutes.splash), AppRoutes.admin);
      expect(appRedirect(admin, AppRoutes.home), AppRoutes.admin);
      expect(appRedirect(admin, AppRoutes.profile), AppRoutes.admin);
      expect(appRedirect(admin, AppRoutes.login), AppRoutes.admin);
      expect(appRedirect(admin, AppRoutes.admin), isNull);
    });

    test('an admin may open the screens a notification links to', () {
      final admin = _customer.copyWith(isAdmin: true);
      expect(appRedirect(admin, AppRoutes.notifications), isNull);
      expect(appRedirect(admin, AppRoutes.product('banh-kem')), isNull);
    });

    test('an admin moves freely inside the admin area', () {
      final admin = _customer.copyWith(isAdmin: true);
      expect(appRedirect(admin, AppRoutes.adminOrder('BK1')), isNull);
      expect(appRedirect(admin, AppRoutes.adminProductEdit('p-1')), isNull);
    });

    test('the bare admin root opens the dashboard', () {
      final admin = _customer.copyWith(isAdmin: true);
      expect(AppRoutes.admin, '/admin/dashboard');
      expect(appRedirect(admin, '/admin'), AppRoutes.admin);
    });

    test('a customer never reaches the admin area', () {
      expect(appRedirect(_customer, AppRoutes.admin), AppRoutes.home);
      expect(appRedirect(_customer, '/admin'), AppRoutes.home);
      expect(
        appRedirect(_customer, AppRoutes.adminOrder('BK1')),
        AppRoutes.home,
      );
    });

    test('onboarding comes first for anyone who has not seen it', () {
      final fresh = _customer.copyWith(hasSeenOnboarding: false);
      expect(appRedirect(fresh, AppRoutes.home), AppRoutes.onboarding);
      expect(appRedirect(fresh, AppRoutes.onboarding), isNull);
      expect(
        appRedirect(fresh.copyWith(isAuthenticated: false), AppRoutes.login),
        AppRoutes.onboarding,
      );
    });

    test('a guest only sees the sign-in screen', () {
      final guest = _customer.copyWith(isAuthenticated: false);
      expect(appRedirect(guest, AppRoutes.splash), AppRoutes.login);
      expect(appRedirect(guest, AppRoutes.home), AppRoutes.login);
      expect(appRedirect(guest, AppRoutes.cart), '/login?from=%2Fcart');
      expect(appRedirect(guest, AppRoutes.login), isNull);
    });

    test('a signed-in customer leaves the start screens for home', () {
      for (final start in [
        AppRoutes.splash,
        AppRoutes.onboarding,
        AppRoutes.login,
      ]) {
        expect(appRedirect(_customer, start), AppRoutes.home, reason: start);
      }
    });

    test('a signed-in customer goes where they asked', () {
      for (final location in [
        AppRoutes.home,
        AppRoutes.profile,
        AppRoutes.cart,
        AppRoutes.order('BK1'),
        AppRoutes.find('bánh'),
      ]) {
        expect(appRedirect(_customer, location), isNull, reason: location);
      }
    });
  });

  group('appRedirect with a link opened from outside the app', () {
    const link = '/products/banh-kem';
    final from = Uri.encodeQueryComponent(link);

    test('the splash keeps the link it was opened with', () {
      final loading = _customer.copyWith(ready: false);
      expect(appRedirect(loading, link), '/splash?from=$from');
      expect(appRedirect(loading, '/splash?from=$from'), isNull);
    });

    test('Android hands over the whole URL: only its path is kept', () {
      // An App Link arrives as https://bakery.lehieu.dev/…, not as a path.
      final loading = _customer.copyWith(ready: false);
      expect(
        appRedirect(loading, 'https://bakery.lehieu.dev$link'),
        '/splash?from=$from',
      );
      expect(
        appRedirect(_customer, 'https://bakery.lehieu.dev/search?q=kem'),
        AppRoutes.find('kem'),
      );
    });

    test('a customer lands on the link once the app has started', () {
      expect(appRedirect(_customer, '/splash?from=$from'), link);
    });

    test('a guest signs in first, then lands on the link', () {
      final guest = _customer.copyWith(isAuthenticated: false);
      expect(appRedirect(guest, '/splash?from=$from'), '/login?from=$from');
      expect(appRedirect(guest, link), '/login?from=$from');
      expect(appRedirect(guest, '/login?from=$from'), isNull);
      expect(appRedirect(_customer, '/login?from=$from'), link);
    });

    test('onboarding comes first and passes the link on', () {
      final fresh = _customer.copyWith(hasSeenOnboarding: false);
      expect(
        appRedirect(fresh, '/splash?from=$from'),
        '/onboarding?from=$from',
      );
      expect(appRedirect(fresh, '/onboarding?from=$from'), isNull);
      expect(appRedirect(_customer, '/onboarding?from=$from'), link);
    });

    test('a link keeps its query through the start screens', () {
      const search = '/find?q=b%C3%A1nh';
      final loading = _customer.copyWith(ready: false);
      final atSplash = appRedirect(loading, search)!;
      expect(appRedirect(_customer, atSplash), search);
    });

    test('an admin lands on admin links only, else the dashboard', () {
      final admin = _customer.copyWith(isAdmin: true);
      final adminLink = Uri.encodeQueryComponent('/admin/orders/BK1');
      expect(
        appRedirect(admin, '/splash?from=$adminLink'),
        '/admin/orders/BK1',
      );
      expect(appRedirect(admin, '/splash?from=$from'), AppRoutes.admin);
    });

    test('only a path of this app is followed', () {
      for (final bad in [
        'https://evil.example/x',
        '//evil.example/x',
        'products',
        AppRoutes.login,
      ]) {
        final target = Uri.encodeQueryComponent(bad);
        expect(
          appRedirect(_customer, '/splash?from=$target'),
          AppRoutes.home,
          reason: bad,
        );
      }
    });

    test("bakery-web's own paths open the app's screen for them", () {
      expect(
        appRedirect(_customer, '/chinh-sach-doi-tra'),
        AppRoutes.page('chinh-sach-doi-tra'),
      );
      expect(
        appRedirect(_customer, '/search?q=tiramisu'),
        AppRoutes.find('tiramisu'),
      );
      // The app's own search tab has no query: it stays a tab.
      expect(appRedirect(_customer, AppRoutes.search), isNull);
      final loading = _customer.copyWith(ready: false);
      expect(
        appRedirect(loading, '/ve-chung-toi'),
        '/splash?from=${Uri.encodeQueryComponent(AppRoutes.page('ve-chung-toi'))}',
      );
    });
  });

  group('AppRoutes', () {
    test('ids and slugs are escaped into their path segment', () {
      expect(AppRoutes.product('a b/c'), '/products/a%20b%2Fc');
      expect(AppRoutes.order('BK1'), '/orders/BK1');
      expect(AppRoutes.blogPost('x'), '/blog/x');
      expect(AppRoutes.page('ve-chung-toi'), '/pages/ve-chung-toi');
      expect(AppRoutes.category('c1'), '/categories/c1');
    });

    test('search carries its query, or none', () {
      expect(AppRoutes.find(), '/find');
      expect(AppRoutes.find('bánh kem'), '/find?q=b%C3%A1nh+kem');
    });

    test('each tab has its own path, in bottom-bar order', () {
      expect(AppRoutes.tabs, [
        AppRoutes.home,
        AppRoutes.search,
        AppRoutes.wishlist,
        AppRoutes.profile,
      ]);
    });
  });
}
