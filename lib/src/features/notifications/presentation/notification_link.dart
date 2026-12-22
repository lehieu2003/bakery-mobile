import 'package:bakery_mobile/src/features/navigation/presentation/controllers/main_tab_controller.dart';
import 'package:bakery_mobile/src/features/pages/presentation/widgets/page_templates.dart';

/// Where a tapped notification leads, read from its `linkUrl`.
///
/// bakery-web writes links to its own pages (`/orders/<number>`,
/// `/products/<id>`, …), absolute with its public URL or relative; an admin
/// may also type any link. Shop pages the app has a screen for open that
/// screen; any other page opens in the browser.
sealed class NotificationLink {
  const NotificationLink(this._value);

  final Object? _value;

  @override
  bool operator ==(Object other) =>
      other.runtimeType == runtimeType &&
      other is NotificationLink &&
      other._value == _value;

  @override
  int get hashCode => Object.hash(runtimeType, _value);

  @override
  String toString() => '$runtimeType($_value)';
}

final class OrderLink extends NotificationLink {
  const OrderLink(this.orderNumber) : super(orderNumber);
  final String orderNumber;
}

final class ProductLink extends NotificationLink {
  const ProductLink(this.productIdOrSlug) : super(productIdOrSlug);
  final String productIdOrSlug;
}

final class BlogPostLink extends NotificationLink {
  const BlogPostLink(this.slug) : super(slug);
  final String slug;
}

final class BlogListLink extends NotificationLink {
  const BlogListLink() : super(null);
}

/// One of the app's built-in pages (`builtInPageSlugs`).
final class InfoPageLink extends NotificationLink {
  const InfoPageLink(this.slug) : super(slug);
  final String slug;
}

final class SearchLink extends NotificationLink {
  const SearchLink(this.query) : super(query);
  final String query;
}

final class CartLink extends NotificationLink {
  const CartLink() : super(null);
}

/// A page that is a bottom-bar tab of the app ([MainTab]).
final class TabLink extends NotificationLink {
  const TabLink(this.tab) : super(tab);
  final int tab;
}

final class ExternalLink extends NotificationLink {
  const ExternalLink(this.uri) : super(uri);
  final Uri uri;
}

/// The shop's public site: links built by a local web server
/// (`localhost`, the emulator's `10.0.2.2`) are opened there.
const _siteHost = 'bakery.lehieu.dev';
const _localHosts = {'localhost', '127.0.0.1', '10.0.2.2'};

/// Reads [raw] into a [NotificationLink]; `null` when there is nothing to
/// open (no link, or not an http(s) link). [apiBaseUrl] is the server this
/// build talks to: its links are the shop's own too.
NotificationLink? parseNotificationLink(
  String? raw, {
  required String apiBaseUrl,
}) {
  final text = raw?.trim() ?? '';
  if (text.isEmpty) return null;
  final uri = Uri.tryParse(text);
  if (uri == null) return null;

  if (uri.hasScheme) {
    if (uri.scheme != 'http' && uri.scheme != 'https') return null;
    if (!_isShopHost(uri.host, apiBaseUrl)) return ExternalLink(uri);
  }

  final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
  final screen = _screenFor(segments, uri.queryParameters);
  if (screen != null) return screen;

  // A shop page with no screen in the app: the live site has it.
  return ExternalLink(
    Uri(
      scheme: 'https',
      host: _siteHost,
      path: uri.path,
      query: uri.hasQuery ? uri.query : null,
    ),
  );
}

bool _isShopHost(String host, String apiBaseUrl) {
  final lower = host.toLowerCase();
  return lower == _siteHost ||
      lower == 'www.$_siteHost' ||
      _localHosts.contains(lower) ||
      lower == Uri.tryParse(apiBaseUrl)?.host.toLowerCase();
}

NotificationLink? _screenFor(List<String> segments, Map<String, String> query) {
  switch (segments) {
    case []:
      return const TabLink(MainTab.home);
    case ['profile']:
      return const TabLink(MainTab.account);
    case ['cart']:
      return const CartLink();
    case ['search']:
      return SearchLink(query['q']?.trim() ?? '');
    case ['blog']:
      return const BlogListLink();
    case ['blog', final slug]:
      return BlogPostLink(slug);
    case ['orders', final orderNumber]:
      return OrderLink(orderNumber);
    case ['products', final idOrSlug]:
      return ProductLink(idOrSlug);
    case [final slug] when builtInPageSlugs.contains(slug):
      return InfoPageLink(slug);
  }
  return null;
}
