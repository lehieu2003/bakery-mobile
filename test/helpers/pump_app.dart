import 'package:bakery_mobile/src/core/l10n/app_locale.dart';
import 'package:bakery_mobile/src/core/navigation/app_navigator.dart';
import 'package:bakery_mobile/src/core/di/app_providers.dart';
import 'package:bakery_mobile/src/core/di/data_providers.dart';
import 'package:bakery_mobile/src/core/theme/app_theme.dart';
import 'package:bakery_mobile/src/features/auth/domain/models/user.dart';
import 'package:bakery_mobile/src/features/auth/presentation/controllers/auth_view_model.dart';
import 'package:bakery_mobile/src/features/navigation/presentation/router/app_router.dart';
import 'package:bakery_mobile/src/features/navigation/presentation/router/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'fake_api_client.dart';

const testCustomer = User(
  id: 'cmm9b9k110001uyzsm6xhx6x4',
  email: 'customer@bakery.test',
  name: 'Linh Nguyen',
  role: 'CUSTOMER',
);

/// Auth with a fixed session — no token storage, no `/api/auth/me`.
class FakeAuthViewModel extends AuthViewModel {
  FakeAuthViewModel({this.user = testCustomer});

  final User? user;

  @override
  AuthState build() => AuthState(user: user);

  @override
  Future<void> bootstrap() async {}

  @override
  Future<void> logout() async => state = const AuthState();
}

/// Overrides wiring [api] under every service, plus a signed-in customer
/// (pass `signedIn: false` for a guest).
List<Override> testOverrides(
  FakeApiClient api, {
  bool signedIn = true,
  List<Override> extra = const [],
}) => [
  apiClientProvider.overrideWithValue(api),
  authViewModelProvider.overrideWith(
    () => FakeAuthViewModel(user: signedIn ? testCustomer : null),
  ),
  ...extra,
];

/// Container for view-model unit tests; disposed automatically.
ProviderContainer makeContainer(
  FakeApiClient api, {
  bool signedIn = true,
  List<Override> extra = const [],
}) {
  final container = ProviderContainer(
    overrides: testOverrides(api, signedIn: signedIn, extra: extra),
  );
  addTearDown(container.dispose);
  return container;
}

/// Pumps [child] as the first screen of a themed app inside a
/// [ProviderScope] backed by [api]. The app's customer routes sit behind it,
/// so a tap that opens a screen (`context.push`) opens the real one. No
/// localization delegates: the app has no l10n yet.
Future<void> pumpApp(
  WidgetTester tester,
  Widget child, {
  required FakeApiClient api,
  bool signedIn = true,
  List<Override> extra = const [],
}) => pumpRoutes(
  tester,
  api: api,
  signedIn: signedIn,
  extra: extra,
  initialLocation: _testScreen,
  routes: [GoRoute(path: _testScreen, builder: (_, _) => child)],
);

/// Pumps the app's customer routes opened at [initialLocation] (a tab of
/// the shell, `/` by default, or any pushed screen), without the startup
/// redirect: the session is the one [testOverrides] sets.
Future<void> pumpRoutes(
  WidgetTester tester, {
  required FakeApiClient api,
  bool signedIn = true,
  List<Override> extra = const [],
  String initialLocation = AppRoutes.home,
  List<RouteBase> routes = const [],
}) async {
  final router = GoRouter(
    // The screens above the shell sit on the app's root navigator.
    navigatorKey: appNavigatorKey,
    initialLocation: initialLocation,
    routes: [...routes, ...customerRoutes()],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: testOverrides(api, signedIn: signedIn, extra: extra),
      child: MaterialApp.router(
        theme: AppTheme.light(),
        locale: appLocale,
        supportedLocales: appSupportedLocales,
        localizationsDelegates: appLocalizationsDelegates,
        routerConfig: router,
      ),
    ),
  );
}

const _testScreen = '/__test';
