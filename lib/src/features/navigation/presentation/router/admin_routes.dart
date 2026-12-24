import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'package:bakery_mobile/src/core/navigation/app_navigator.dart';
import 'package:bakery_mobile/src/features/admin/audit/presentation/screens/audit_screen.dart';
import 'package:bakery_mobile/src/features/admin/categories/presentation/screens/categories_screen.dart';
import 'package:bakery_mobile/src/features/admin/content/banners/presentation/screens/banners_screen.dart';
import 'package:bakery_mobile/src/features/admin/content/blog/presentation/screens/blog_posts_screen.dart';
import 'package:bakery_mobile/src/features/admin/content/notifications/presentation/screens/notifications_screen.dart';
import 'package:bakery_mobile/src/features/admin/coupons/presentation/screens/coupons_screen.dart';
import 'package:bakery_mobile/src/features/admin/customers/presentation/screens/customer_detail_screen.dart';
import 'package:bakery_mobile/src/features/admin/customers/presentation/screens/customers_screen.dart';
import 'package:bakery_mobile/src/features/admin/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:bakery_mobile/src/features/admin/membership/presentation/screens/membership_screen.dart';
import 'package:bakery_mobile/src/features/admin/orders/presentation/screens/order_detail_screen.dart';
import 'package:bakery_mobile/src/features/admin/orders/presentation/screens/orders_screen.dart';
import 'package:bakery_mobile/src/features/admin/product-attributes/presentation/screens/product_attributes_screen.dart';
import 'package:bakery_mobile/src/features/admin/products/presentation/screens/product_form_screen.dart';
import 'package:bakery_mobile/src/features/admin/products/presentation/screens/products_screen.dart';
import 'package:bakery_mobile/src/features/admin/settings/presentation/screens/settings_screen.dart';
import 'package:bakery_mobile/src/features/admin/shell/domain/admin_section.dart';
import 'package:bakery_mobile/src/features/admin/shell/presentation/screens/admin_shell.dart';

/// The admin area: [AdminShell] (app bar and section drawer) around the
/// current section, one path per section (`AdminSectionPath`).
///
/// Picking a section replaces the page without a transition, as the old
/// nested navigator did. The product form opens inside the shell; order and
/// customer details cover it (root navigator), as before.
RouteBase adminRoutes() => ShellRoute(
  pageBuilder: (_, state, child) => NoTransitionPage(
    key: state.pageKey,
    child: AdminShell(
      section: AdminSectionPath.of(state.uri.path),
      child: child,
    ),
  ),
  routes: [
    for (final section in AdminSection.values)
      GoRoute(
        path: section.path,
        pageBuilder: (_, state) => NoTransitionPage(
          key: state.pageKey,
          child: _sectionScreen(section),
        ),
        routes: _screensBelow(section),
      ),
  ],
);

Widget _sectionScreen(AdminSection section) => switch (section) {
  AdminSection.dashboard => const DashboardScreen(),
  AdminSection.orders => const OrdersScreen(),
  AdminSection.customers => const CustomersScreen(),
  AdminSection.coupons => const CouponsScreen(),
  AdminSection.products => const ProductsScreen(),
  AdminSection.categories => const CategoriesScreen(),
  AdminSection.productAttributes => const ProductAttributesScreen(),
  AdminSection.membership => const MembershipScreen(),
  AdminSection.banners => const BannersScreen(),
  AdminSection.notifications => const NotificationsScreen(),
  AdminSection.blog => const BlogPostsScreen(),
  AdminSection.audit => const AuditScreen(),
  AdminSection.settings => const SettingsScreen(),
};

/// Screens opened from a section, relative to its path.
List<RouteBase> _screensBelow(AdminSection section) => switch (section) {
  AdminSection.orders => [
    GoRoute(
      path: ':orderNumber',
      parentNavigatorKey: appNavigatorKey,
      builder: (_, state) =>
          OrderDetailScreen(orderNumber: state.pathParameters['orderNumber']!),
    ),
  ],
  AdminSection.customers => [
    GoRoute(
      path: ':id',
      parentNavigatorKey: appNavigatorKey,
      builder: (_, state) =>
          CustomerDetailScreen(customerId: state.pathParameters['id']!),
    ),
  ],
  AdminSection.products => [
    GoRoute(
      path: 'new',
      builder: (_, _) => const ProductFormScreen(productId: null),
    ),
    GoRoute(
      path: ':id/edit',
      builder: (_, state) =>
          ProductFormScreen(productId: state.pathParameters['id']),
    ),
  ],
  _ => const [],
};
