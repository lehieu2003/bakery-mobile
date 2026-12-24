import 'package:bakery_mobile/src/core/l10n/app_locale.dart';
import 'package:bakery_mobile/src/core/navigation/app_navigator.dart';
import 'package:bakery_mobile/src/core/theme/app_theme.dart';
import 'package:bakery_mobile/src/features/navigation/presentation/router/admin_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// The app's admin routes (AdminShell included) opened at [location], as
/// the app builds them, without the startup redirect. Disposed after the test.
GoRouter adminTestRouter(String location) {
  final router = GoRouter(
    navigatorKey: appNavigatorKey,
    initialLocation: location,
    routes: [adminRoutes()],
  );
  addTearDown(router.dispose);
  return router;
}

/// A [MaterialApp] on [router]; wrap it in the test's provider scope.
Widget adminTestApp(GoRouter router) => MaterialApp.router(
  theme: AppTheme.light(),
  locale: appLocale,
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  routerConfig: router,
);
