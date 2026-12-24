/// Every location of the app. Paths follow bakery-web's pages where the app
/// has the same screen (`/products/<id>`, `/orders/<number>`, `/blog/<slug>`),
/// so a link to the shop can later open the app on the same screen.
abstract final class AppRoutes {
  // Start: chosen by the router's redirect, never pushed.
  static const splash = '/splash';
  static const blocked = '/blocked';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const admin = '/admin';

  // The customer shell's tabs, in bottom-bar order (see [tabs]).
  static const home = '/';
  static const search = '/search';
  static const wishlist = '/wishlist';
  static const profile = '/profile';

  // Screens pushed above the shell, without the bottom bar.
  static const cart = '/cart';
  static const checkout = '/checkout';
  static const notifications = '/notifications';
  static const blog = '/blog';
  static const pages = '/pages';
  static const addresses = '/addresses';
  static const deleteAccount = '/delete-account';

  static String product(String idOrSlug) => '/products/${_segment(idOrSlug)}';
  static String order(String orderNumber) => '/orders/${_segment(orderNumber)}';
  static String blogPost(String slug) => '/blog/${_segment(slug)}';
  static String page(String slug) => '/pages/${_segment(slug)}';
  static String category(String id) => '/categories/${_segment(id)}';

  /// The search screen opened on top of a page (from home's search bar or a
  /// link), with its own back button; the search *tab* is [search].
  static String find([String? query]) => Uri(
    path: '/find',
    queryParameters: query == null ? null : {'q': query},
  ).toString();

  /// Tab paths by `MainTab` index.
  static const tabs = [home, search, wishlist, profile];

  /// The screens only the router's redirect leads to.
  static const startScreens = {splash, blocked, onboarding, login};

  static String _segment(String value) => Uri.encodeComponent(value);
}
