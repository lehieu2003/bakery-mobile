import 'package:bakery_mobile/main.dart';
import 'package:bakery_mobile/src/core/di/app_providers.dart';
import 'package:bakery_mobile/src/features/auth/domain/models/user.dart';
import 'package:bakery_mobile/src/features/auth/presentation/controllers/auth_view_model.dart';
import 'package:bakery_mobile/src/features/auth/presentation/screens/auth_screen.dart';
import 'package:bakery_mobile/src/features/onboarding/presentation/controllers/onboarding_view_model.dart';
import 'package:bakery_mobile/src/features/pages/presentation/screens/page_detail_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/open_app_guard.dart';

/// Signed in as a customer, or a guest who signs in with [signIn].
class _FakeAuthViewModel extends AuthViewModel {
  _FakeAuthViewModel({required this.signedIn});

  final bool signedIn;

  static const _customer = User(
    id: 'c-1',
    email: 'customer@bakery.vn',
    name: 'Long',
    role: 'CUSTOMER',
  );

  @override
  AuthState build() => AuthState(user: signedIn ? _customer : null);

  @override
  Future<void> bootstrap() async {}

  void signIn() => state = state.copyWith(user: _customer);
}

class _SeenOnboarding extends OnboardingViewModel {
  @override
  OnboardingState build() => const OnboardingState(hasSeenOnboarding: true);

  @override
  Future<void> bootstrap() async {}
}

/// Starts the app the way Android does for an App Link: the link is the
/// platform's initial route.
Future<void> _openAppWithLink(
  WidgetTester tester,
  String link,
  _FakeAuthViewModel auth,
) async {
  tester.binding.platformDispatcher.defaultRouteNameTestValue = link;
  addTearDown(tester.binding.platformDispatcher.clearDefaultRouteNameTestValue);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authViewModelProvider.overrideWith(() => auth),
        onboardingViewModelProvider.overrideWith(_SeenOnboarding.new),
        openAppGuardOverride(),
      ],
      child: const BakeryMobileApp(),
    ),
  );
  // Past the splash's minimum time, then the redirect's frame.
  await tester.pump(const Duration(milliseconds: 1300));
  await tester.pump();
}

void main() {
  testWidgets('a link to a bakery-web page opens its screen after the splash', (
    tester,
  ) async {
    await _openAppWithLink(
      tester,
      'https://bakery.lehieu.dev/chinh-sach-doi-tra',
      _FakeAuthViewModel(signedIn: true),
    );

    expect(find.byType(PageDetailScreen), findsOneWidget);
    final router = ProviderScope.containerOf(
      tester.element(find.byType(PageDetailScreen)),
    ).read(appRouterProvider);
    expect(router.state.uri.path, '/pages/chinh-sach-doi-tra');
  });

  testWidgets('a guest opening a link signs in, then lands on it', (
    tester,
  ) async {
    final auth = _FakeAuthViewModel(signedIn: false);
    await _openAppWithLink(tester, '/chinh-sach-doi-tra', auth);

    expect(find.byType(AuthScreen), findsOneWidget);
    expect(find.byType(PageDetailScreen), findsNothing);

    auth.signIn();
    await tester.pump();
    await tester.pump();

    expect(find.byType(PageDetailScreen), findsOneWidget);
  });
}
