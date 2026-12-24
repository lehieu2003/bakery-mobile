import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:bakery_mobile/src/core/di/app_providers.dart';
import 'package:bakery_mobile/src/features/navigation/presentation/router/app_routes.dart';
import 'package:bakery_mobile/src/features/notifications/presentation/notification_link.dart';

/// Where [link] opens in the app, or `null` for a page that only the
/// browser can show ([ExternalLink]).
String? notificationLinkLocation(NotificationLink link) => switch (link) {
  OrderLink(:final orderNumber) => AppRoutes.order(orderNumber),
  ProductLink(:final productIdOrSlug) => AppRoutes.product(productIdOrSlug),
  BlogPostLink(:final slug) => AppRoutes.blogPost(slug),
  BlogListLink() => AppRoutes.blog,
  InfoPageLink(:final slug) => AppRoutes.page(slug),
  SearchLink(:final query) => AppRoutes.find(query),
  CartLink() => AppRoutes.cart,
  TabLink(:final tab) => AppRoutes.tabs[tab],
  ExternalLink() => null,
};

/// Opens [link] from a screen of the app: a screen of the app is pushed, a
/// tab link goes back to the customer shell on that tab, any other page
/// opens in the browser.
Future<void> openNotificationLink(
  BuildContext context,
  WidgetRef ref,
  NotificationLink link,
) async {
  switch (link) {
    case TabLink():
      // The admin area has no customer tabs.
      if (ref.read(authViewModelProvider).user?.role == 'ADMIN') return;
      context.go(notificationLinkLocation(link)!);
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
      context.push(notificationLinkLocation(link)!);
  }
}
