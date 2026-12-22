import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bakery_mobile/src/core/di/app_providers.dart';
import 'package:bakery_mobile/src/features/blog/presentation/screens/blog_detail_screen.dart';
import 'package:bakery_mobile/src/features/blog/presentation/screens/blog_screen.dart';
import 'package:bakery_mobile/src/features/cart/presentation/screens/cart_screen.dart';
import 'package:bakery_mobile/src/features/catalog/presentation/screens/product_detail_screen.dart';
import 'package:bakery_mobile/src/features/catalog/presentation/screens/search_screen.dart';
import 'package:bakery_mobile/src/features/notifications/presentation/notification_link.dart';
import 'package:bakery_mobile/src/features/orders/presentation/screens/order_detail_screen.dart';
import 'package:bakery_mobile/src/features/pages/presentation/screens/page_detail_screen.dart';

/// Opens [link] from a screen of the app: a screen of the app is pushed, a
/// tab link goes back to the customer shell on that tab, any other page
/// opens in the browser.
Future<void> openNotificationLink(
  BuildContext context,
  WidgetRef ref,
  NotificationLink link,
) async {
  final Widget? screen = switch (link) {
    OrderLink(:final orderNumber) => OrderDetailScreen(
      orderNumber: orderNumber,
    ),
    ProductLink(:final productIdOrSlug) => ProductDetailScreen(
      productIdOrSlug: productIdOrSlug,
    ),
    BlogPostLink(:final slug) => BlogDetailScreen(slug: slug),
    BlogListLink() => const BlogScreen(),
    InfoPageLink(:final slug) => PageDetailScreen(slug: slug),
    SearchLink(:final query) => SearchScreen(initialQuery: query),
    CartLink() => const CartScreen(),
    TabLink() || ExternalLink() => null,
  };
  if (screen != null) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    return;
  }

  switch (link) {
    case TabLink(:final tab):
      // The admin area has no customer tabs.
      if (ref.read(authViewModelProvider).user?.role == 'ADMIN') return;
      Navigator.of(context).popUntil((route) => route.isFirst);
      ref.read(mainTabProvider.notifier).select(tab);
    case ExternalLink(:final uri):
      final messenger = ScaffoldMessenger.of(context);
      final opened = await ref
          .read(externalUrlOpenerProvider)(uri)
          .catchError((_) => false);
      if (!opened) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Không mở được liên kết.')),
        );
      }
    default:
      break;
  }
}
