import 'package:bakery_mobile/src/features/navigation/presentation/router/app_routes.dart';
import 'package:bakery_mobile/src/features/pages/presentation/widgets/page_templates.dart';

/// What the router needs to know to pick the screen: the startup, guard,
/// session and onboarding state, read together.
class GateSnapshot {
  const GateSnapshot({
    required this.ready,
    required this.blocked,
    required this.isAuthenticated,
    required this.isAdmin,
    required this.hasSeenOnboarding,
  });

  /// Startup is done: session, onboarding and guard are read, and the
  /// splash has shown long enough.
  final bool ready;

  /// Maintenance or a forced update: nobody gets in.
  final bool blocked;
  final bool isAuthenticated;
  final bool isAdmin;
  final bool hasSeenOnboarding;

  GateSnapshot copyWith({
    bool? ready,
    bool? blocked,
    bool? isAuthenticated,
    bool? isAdmin,
    bool? hasSeenOnboarding,
  }) => GateSnapshot(
    ready: ready ?? this.ready,
    blocked: blocked ?? this.blocked,
    isAuthenticated: isAuthenticated ?? this.isAuthenticated,
    isAdmin: isAdmin ?? this.isAdmin,
    hasSeenOnboarding: hasSeenOnboarding ?? this.hasSeenOnboarding,
  );

  @override
  bool operator ==(Object other) =>
      other is GateSnapshot &&
      other.ready == ready &&
      other.blocked == blocked &&
      other.isAuthenticated == isAuthenticated &&
      other.isAdmin == isAdmin &&
      other.hasSeenOnboarding == hasSeenOnboarding;

  @override
  int get hashCode =>
      Object.hash(ready, blocked, isAuthenticated, isAdmin, hasSeenOnboarding);
}

/// Where the router sends a request for [location] (path and query), or
/// `null` to let it through. The order of the rules is the order of the old
/// gate's checks: splash, blocked, admin, onboarding, signed in, guest.
///
/// A link opened from outside the app (an Android App Link to bakery-web)
/// is not lost on the way: the start screens carry it as `?from=` and the
/// app opens it once started and signed in, like web's callback URL.
String? appRedirect(GateSnapshot gate, String location) {
  // An App Link arrives as the whole URL (https://bakery.lehieu.dev/…):
  // the screen is in its path and query. Android only hands over the
  // shop's own links (see AndroidManifest.xml).
  final full = Uri.parse(location);
  final uri = Uri(path: full.path, query: full.hasQuery ? full.query : null);
  location = uri.toString();
  final path = uri.path;
  final atStart = AppRoutes.startScreens.contains(path);

  // The screen asked for: carried by a start screen, or this location with
  // bakery-web's own paths read as the app's.
  final requested = atStart
      ? _appPath(uri.queryParameters['from'])
      : _appLocationOfWebPath(uri) ?? location;
  final carried = requested == AppRoutes.home ? null : requested;

  String? stay(String target) {
    if (path == target && uri.queryParameters['from'] == carried) return null;
    return carried == null
        ? target
        : '$target?from=${Uri.encodeQueryComponent(carried)}';
  }

  if (!gate.ready) return stay(AppRoutes.splash);

  // Maintenance and forced updates block everyone, admins included: the
  // policy is a file on bakery-web, so nobody is locked out of changing it.
  if (gate.blocked) return stay(AppRoutes.blocked);

  bool isAdminArea(String location) {
    final path = Uri.parse(location).path;
    return path == AppRoutes.adminRoot ||
        path.startsWith('${AppRoutes.adminRoot}/');
  }

  // ADMIN goes straight to the admin area (onboarding is customer-facing),
  // and may still open the shared screens a notification links to.
  if (gate.isAuthenticated && gate.isAdmin) {
    if (atStart) {
      return requested != null && isAdminArea(requested)
          ? requested
          : AppRoutes.admin;
    }
    if (AppRoutes.tabs.contains(path) || path == AppRoutes.adminRoot) {
      return AppRoutes.admin;
    }
    return requested == location ? null : requested;
  }

  if (!gate.hasSeenOnboarding) return stay(AppRoutes.onboarding);

  if (gate.isAuthenticated) {
    if (requested == null || isAdminArea(requested)) return AppRoutes.home;
    return requested == location ? null : requested;
  }

  return stay(AppRoutes.login);
}

/// [from] when it is a screen of this app to open after the start screens:
/// a path of its own (not another site, not a start screen).
String? _appPath(String? from) {
  if (from == null || !from.startsWith('/') || from.startsWith('//')) {
    return null;
  }
  final path = Uri.tryParse(from)?.path;
  if (path == null || AppRoutes.startScreens.contains(path)) return null;
  return from;
}

/// The app's location for a bakery-web page whose path differs from the
/// app's: the info pages (`/chinh-sach-doi-tra` → `/pages/…`) and a search
/// with a query (`/search?q=` → the search screen with it). `null` when the
/// path is the app's own.
String? _appLocationOfWebPath(Uri uri) {
  final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
  if (segments.length == 1 && builtInPageSlugs.contains(segments.single)) {
    return AppRoutes.page(segments.single);
  }
  final query = uri.queryParameters['q'];
  if (uri.path == AppRoutes.search && query != null) {
    return AppRoutes.find(query);
  }
  return null;
}
