import 'package:bakery_mobile/src/features/navigation/presentation/router/app_routes.dart';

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

/// Where the router sends a request for [location], or `null` to let it
/// through. The order of the rules is the order of `AppGate`'s checks:
/// splash, blocked, admin, onboarding, signed in, guest.
String? appRedirect(GateSnapshot gate, String location) {
  String? stay(String target) => location == target ? null : target;

  if (!gate.ready) return stay(AppRoutes.splash);

  // Maintenance and forced updates block everyone, admins included: the
  // policy is a file on bakery-web, so nobody is locked out of changing it.
  if (gate.blocked) return stay(AppRoutes.blocked);

  final isAdminArea =
      location == AppRoutes.adminRoot ||
      location.startsWith('${AppRoutes.adminRoot}/');

  // ADMIN goes straight to the admin area (onboarding is customer-facing),
  // and may still open the shared screens a notification links to.
  if (gate.isAuthenticated && gate.isAdmin) {
    final isCustomerHome =
        AppRoutes.startScreens.contains(location) ||
        AppRoutes.tabs.contains(location);
    return isCustomerHome || location == AppRoutes.adminRoot
        ? AppRoutes.admin
        : null;
  }

  if (!gate.hasSeenOnboarding) return stay(AppRoutes.onboarding);

  if (gate.isAuthenticated) {
    if (isAdminArea || AppRoutes.startScreens.contains(location)) {
      return AppRoutes.home;
    }
    return null;
  }

  return stay(AppRoutes.login);
}
