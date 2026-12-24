import 'package:bakery_mobile/src/core/di/app_providers.dart';
import 'package:bakery_mobile/src/features/admin/shell/domain/admin_section.dart';
import 'package:bakery_mobile/src/features/admin/coupons/presentation/screens/coupons_screen.dart';
import 'package:bakery_mobile/src/features/admin/shell/presentation/screens/admin_shell.dart';
import 'package:bakery_mobile/src/features/auth/domain/models/user.dart';
import 'package:bakery_mobile/src/features/auth/presentation/controllers/auth_view_model.dart';
import 'package:bakery_mobile/main.dart';
import 'package:bakery_mobile/src/features/navigation/presentation/screens/app_shell.dart';
import 'package:bakery_mobile/src/features/onboarding/presentation/controllers/onboarding_view_model.dart';
import 'package:bakery_mobile/src/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:bakery_mobile/src/features/navigation/presentation/router/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/admin_router.dart';
import 'helpers/open_app_guard.dart';

/// Fake pattern như test/auth_view_model_test.dart: subclass + override.
class _FakeAdminAuthViewModel extends AuthViewModel {
  bool logoutCalled = false;

  @override
  AuthState build() => const AuthState(
    user: User(
      id: 'a-1',
      email: 'admin@bakery.vn',
      name: 'Hieu',
      role: 'ADMIN',
    ),
  );

  @override
  Future<void> bootstrap() async {}

  @override
  Future<void> logout() async {
    logoutCalled = true;
    state = state.copyWith(clearUser: true);
  }
}

class _FakeCustomerAuthViewModel extends AuthViewModel {
  @override
  AuthState build() => const AuthState(
    user: User(
      id: 'c-1',
      email: 'customer@bakery.vn',
      name: 'Long',
      role: 'CUSTOMER',
    ),
  );

  @override
  Future<void> bootstrap() async {}
}

class _FakeOnboardingViewModel extends OnboardingViewModel {
  _FakeOnboardingViewModel({this.hasSeenOnboarding = false});

  final bool hasSeenOnboarding;

  @override
  OnboardingState build() =>
      OnboardingState(hasSeenOnboarding: hasSeenOnboarding);

  @override
  Future<void> bootstrap() async {}
}

Future<void> _pumpAppGate(
  WidgetTester tester, {
  required AuthViewModel Function() createAuth,
  required OnboardingViewModel Function() createOnboarding,
  Key? scopeKey,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      // A distinct key per scenario forces Flutter to re-inflate the subtree
      // (same-type roots would reuse the element and keep the old container).
      key: scopeKey,
      overrides: [
        authViewModelProvider.overrideWith(createAuth),
        onboardingViewModelProvider.overrideWith(createOnboarding),
        openAppGuardOverride(),
      ],
      child: const BakeryMobileApp(),
    ),
  );
  // AppGate runs its bootstrap in a postFrameCallback followed by a fixed
  // 1200ms delay — advance past the delay gate, then flush the gate frame.
  await tester.pump(const Duration(milliseconds: 1300));
  await tester.pump();
}

void main() {
  // AdminShell renders the real DashboardScreen, whose load reads the token
  // (TokenStorage: SharedPreferences + secure storage) before the request
  // fails offline. Unmocked, that read never completes and pumpAndSettle
  // times out.
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  testWidgets('T1: ADMIN goes straight to AdminShell, never to onboarding', (
    tester,
  ) async {
    await _pumpAppGate(
      tester,
      createAuth: _FakeAdminAuthViewModel.new,
      createOnboarding: _FakeOnboardingViewModel.new,
    );

    expect(find.byType(AdminShell), findsOneWidget);
    expect(find.byType(OnboardingScreen), findsNothing);
    expect(find.byType(MainLayout), findsNothing);
  });

  testWidgets('T2: CUSTOMER sees onboarding first, then MainLayout once seen', (
    tester,
  ) async {
    await _pumpAppGate(
      tester,
      createAuth: _FakeCustomerAuthViewModel.new,
      createOnboarding: _FakeOnboardingViewModel.new,
    );

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.byType(MainLayout), findsNothing);
    expect(find.byType(AdminShell), findsNothing);

    // Same customer, onboarding already seen → customer MainLayout.
    await _pumpAppGate(
      tester,
      createAuth: _FakeCustomerAuthViewModel.new,
      createOnboarding: () => _FakeOnboardingViewModel(hasSeenOnboarding: true),
      scopeKey: const ValueKey('customer-onboarding-seen'),
    );

    expect(find.byType(MainLayout), findsOneWidget);
    expect(find.byType(AdminShell), findsNothing);

    // Unmount the tree so the home tab's periodic banner timer is cancelled.
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'T3: AdminShell drawer lists 13 sections in 5 groups and navigates',
    (tester) async {
      final router = adminTestRouter(AppRoutes.admin);
      await tester.pumpWidget(ProviderScope(child: adminTestApp(router)));

      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();

      // 13 section titles. 'Tổng quan' matches 3 widgets while the drawer is
      // open — the AppBar title (current section), the overview group header and
      // the dashboard item all carry the same pinned label; every other section
      // title is unique in this state.
      for (final section in AdminSection.values) {
        expect(
          find.text(section.vietnameseTitle),
          section == AdminSection.dashboard ? findsNWidgets(3) : findsOneWidget,
          reason: 'Drawer item missing: ${section.vietnameseTitle}',
        );
      }

      // 5 group headers, in web sidebar order ('Tổng quan' is covered above).
      for (final groupTitle in [
        'Bán hàng',
        'Cửa hàng',
        'Nội dung',
        'Hệ thống',
      ]) {
        expect(
          find.text(groupTitle),
          findsOneWidget,
          reason: 'Drawer group header missing: $groupTitle',
        );
      }

      // Every spec module has a real screen since phase 6; navigation is
      // exercised with Coupon (its API call fails offline — the screen's
      // retry state is the expected render).
      await tester.tap(find.text('Coupon'));
      await tester.pumpAndSettle();

      expect(find.byType(CouponsScreen), findsOneWidget);
      expect(find.text('Coupon'), findsOneWidget);
      // The section has its own path and replaces the previous one: like
      // the old nested navigator, there is no back stack between sections.
      expect(router.state.uri.path, AdminSection.coupons.path);
      expect(router.canPop(), isFalse);
    },
  );

  testWidgets('T4: avatar popup menu logout calls AuthViewModel.logout', (
    tester,
  ) async {
    final fakeAuth = _FakeAdminAuthViewModel();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authViewModelProvider.overrideWith(() => fakeAuth)],
        child: adminTestApp(adminTestRouter(AppRoutes.admin)),
      ),
    );

    await tester.tap(find.byKey(const Key('admin_shell_avatar')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Đăng xuất'));
    await tester.pumpAndSettle();

    expect(fakeAuth.logoutCalled, isTrue);
  });

  testWidgets('T5: picking the current section only closes the drawer', (
    tester,
  ) async {
    final router = adminTestRouter(AdminSection.coupons.path);
    await tester.pumpWidget(ProviderScope(child: adminTestApp(router)));

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Coupon'));
    await tester.pumpAndSettle();

    expect(find.byType(Drawer), findsNothing);
    expect(router.state.uri.path, AdminSection.coupons.path);
    expect(find.byType(CouponsScreen), findsOneWidget);
  });
}
