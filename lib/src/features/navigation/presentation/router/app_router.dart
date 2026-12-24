import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:bakery_mobile/src/core/di/app_providers.dart';
import 'package:bakery_mobile/src/core/navigation/app_navigator.dart';
import 'package:bakery_mobile/src/features/addresses/presentation/screens/addresses_screen.dart';
import 'package:bakery_mobile/src/features/app_guard/presentation/screens/app_blocked_screen.dart';
import 'package:bakery_mobile/src/features/app_guard/presentation/soft_update_offer.dart';
import 'package:bakery_mobile/src/features/auth/presentation/screens/auth_screen.dart';
import 'package:bakery_mobile/src/features/blog/presentation/screens/blog_detail_screen.dart';
import 'package:bakery_mobile/src/features/blog/presentation/screens/blog_screen.dart';
import 'package:bakery_mobile/src/features/cart/presentation/screens/cart_screen.dart';
import 'package:bakery_mobile/src/features/cart/presentation/screens/checkout_screen.dart';
import 'package:bakery_mobile/src/features/catalog/domain/models/category.dart';
import 'package:bakery_mobile/src/features/catalog/presentation/screens/category_screen.dart';
import 'package:bakery_mobile/src/features/catalog/presentation/screens/home_screen.dart';
import 'package:bakery_mobile/src/features/catalog/presentation/screens/product_detail_screen.dart';
import 'package:bakery_mobile/src/features/catalog/presentation/screens/search_screen.dart';
import 'package:bakery_mobile/src/features/navigation/presentation/router/admin_routes.dart';
import 'package:bakery_mobile/src/features/navigation/presentation/router/app_redirect.dart';
import 'package:bakery_mobile/src/features/navigation/presentation/router/app_routes.dart';
import 'package:bakery_mobile/src/features/navigation/presentation/screens/app_shell.dart';
import 'package:bakery_mobile/src/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:bakery_mobile/src/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:bakery_mobile/src/features/onboarding/presentation/screens/splash_screen.dart';
import 'package:bakery_mobile/src/features/orders/presentation/screens/order_detail_screen.dart';
import 'package:bakery_mobile/src/features/pages/presentation/screens/page_detail_screen.dart';
import 'package:bakery_mobile/src/features/pages/presentation/screens/pages_screen.dart';
import 'package:bakery_mobile/src/features/profile/presentation/screens/delete_account_screen.dart';
import 'package:bakery_mobile/src/features/profile/presentation/screens/profile_screen.dart';
import 'package:bakery_mobile/src/features/wishlist/presentation/screens/wishlist_screen.dart';

/// The app's router: [appRedirect] picks the start screen from the session,
/// onboarding and guard state (re-run whenever that state changes), and
/// [customerRoutes] are every screen a signed-in user can open.
GoRouter buildAppRouter(Ref ref) {
  GateSnapshot read() {
    final startupDone = ref.read(appStartupProvider);
    final auth = ref.read(authViewModelProvider);
    final onboarding = ref.read(onboardingViewModelProvider);
    final guard = ref.read(appGuardViewModelProvider);
    return GateSnapshot(
      ready:
          startupDone &&
          !auth.isBootstrapping &&
          !onboarding.isBootstrapping &&
          !guard.isChecking,
      blocked: guard.status.blocksApp,
      isAuthenticated: auth.isAuthenticated,
      isAdmin: auth.isAuthenticated && auth.user?.role == 'ADMIN',
      hasSeenOnboarding: onboarding.hasSeenOnboarding,
    );
  }

  // Notifies only when the snapshot really changes (GateSnapshot ==), so
  // unrelated session updates do not re-run the redirect.
  final gate = ValueNotifier<GateSnapshot>(read());
  void refresh(_, _) => gate.value = read();
  ref
    ..listen(appStartupProvider, refresh)
    ..listen(authViewModelProvider, refresh)
    ..listen(onboardingViewModelProvider, refresh)
    ..listen(appGuardViewModelProvider, refresh);

  final router = GoRouter(
    navigatorKey: appNavigatorKey,
    initialLocation: AppRoutes.splash,
    refreshListenable: gate,
    redirect: (_, state) => appRedirect(gate.value, state.uri.toString()),
    routes: [
      _startScreen(AppRoutes.splash, const SplashScreen()),
      _startScreen(AppRoutes.blocked, const _BlockedScreen()),
      _startScreen(AppRoutes.onboarding, const _OnboardingScreen()),
      _startScreen(AppRoutes.login, const AuthScreen()),
      adminRoutes(),
      ...customerRoutes(),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    gate.dispose();
  });
  return router;
}

/// A screen the redirect switches to. It replaces the previous one in a
/// single frame, as the old gate did: the redirect is not a navigation the
/// user made, so there is nothing to animate.
GoRoute _startScreen(String path, Widget screen) => GoRoute(
  path: path,
  pageBuilder: (_, state) =>
      NoTransitionPage(key: state.pageKey, child: screen),
);

/// The customer shell (one branch per tab), and every screen opened above
/// it: those sit under the home route on the root navigator, so they cover
/// the bottom bar, and a link that opens one directly (`go`) still has home
/// under it to go back to. Pushed from another tab, they keep that tab.
List<RouteBase> customerRoutes() => [
  StatefulShellRoute.indexedStack(
    // Reached only through the redirect (or `go` home), like a start screen.
    pageBuilder: (_, state, navigationShell) => NoTransitionPage(
      key: state.pageKey,
      child: MainLayout(navigationShell: navigationShell),
    ),
    branches: [
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: AppRoutes.home,
            builder: (_, _) => const HomeScreen(),
            routes: [
              _above(AppRoutes.cart, (_, _) => const CartScreen()),
              _above(AppRoutes.checkout, (_, _) => const CheckoutScreen()),
              _above(
                AppRoutes.notifications,
                (_, _) => const NotificationsScreen(),
              ),
              _above(AppRoutes.blog, (_, _) => const BlogScreen()),
              _above(
                '${AppRoutes.blog}/:slug',
                (_, state) =>
                    BlogDetailScreen(slug: state.pathParameters['slug']!),
              ),
              _above(AppRoutes.pages, (_, _) => const PagesScreen()),
              _above(
                '${AppRoutes.pages}/:slug',
                (_, state) =>
                    PageDetailScreen(slug: state.pathParameters['slug']!),
              ),
              _above(AppRoutes.addresses, (_, _) => const AddressesScreen()),
              _above(
                AppRoutes.deleteAccount,
                (_, _) => const DeleteAccountScreen(),
              ),
              _above(
                '/products/:idOrSlug',
                (_, state) => ProductDetailScreen(
                  productIdOrSlug: state.pathParameters['idOrSlug']!,
                ),
              ),
              _above(
                '/orders/:orderNumber',
                (_, state) => OrderDetailScreen(
                  orderNumber: state.pathParameters['orderNumber']!,
                ),
              ),
              _above('/categories/:id', (_, state) {
                // Opened from the app, the category comes along (name,
                // image); a bare link only has the id.
                final id = state.pathParameters['id']!;
                final category = state.extra is Category
                    ? state.extra! as Category
                    : Category(id: id, name: 'Danh mục', slug: id);
                return CategoryScreen(category: category);
              }),
              _above(
                '/find',
                (_, state) => SearchScreen(
                  initialQuery: state.uri.queryParameters['q'] ?? '',
                ),
              ),
            ],
          ),
        ],
      ),
      _tab(AppRoutes.search, const SearchScreen()),
      _tab(AppRoutes.wishlist, const WishlistScreen()),
      _tab(AppRoutes.profile, const ProfileScreen()),
    ],
  ),
];

/// A screen above the shell at [path] (absolute, as in [AppRoutes]), as a
/// sub-route of home on the root navigator.
GoRoute _above(String path, GoRouterWidgetBuilder builder) => GoRoute(
  path: path.substring(1),
  parentNavigatorKey: appNavigatorKey,
  builder: builder,
);

StatefulShellBranch _tab(String path, Widget screen) => StatefulShellBranch(
  routes: [GoRoute(path: path, builder: (_, _) => screen)],
);

class _OnboardingScreen extends ConsumerWidget {
  const _OnboardingScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) => OnboardingScreen(
    onComplete: ref.read(onboardingViewModelProvider.notifier).complete,
  );
}

class _BlockedScreen extends ConsumerWidget {
  const _BlockedScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The splash replaces this screen while the policy is read again, so
    // the retry runs on the container, not on this widget's ref.
    final container = ProviderScope.containerOf(context, listen: false);
    final status = ref.watch(appGuardViewModelProvider).status;
    // Once unblocked, the router leaves this screen; until its page is gone
    // it shows the splash rather than a block that no longer applies.
    if (!status.blocksApp) return const SplashScreen();
    return AppBlockedScreen(
      status: status,
      // Maintenance "Thử lại": reads the policy again.
      onRetry: () async {
        await container.read(appGuardViewModelProvider.notifier).bootstrap();
        await offerSoftUpdate(container);
      },
      onUpdate: openStore,
    );
  }
}
