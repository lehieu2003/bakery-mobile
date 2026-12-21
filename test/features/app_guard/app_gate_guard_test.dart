import 'package:bakery_mobile/src/core/di/data_providers.dart';
import 'package:bakery_mobile/src/core/theme/app_theme.dart';
import 'package:bakery_mobile/src/features/app_guard/presentation/screens/app_blocked_screen.dart';
import 'package:bakery_mobile/src/features/navigation/presentation/screens/app_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lehieu_app_guard/lehieu_app_guard.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _splashWait = Duration(milliseconds: 1300);

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({'bakery_onboarding_seen': true});
  });

  /// Pumps [AppGate] with a guard on version 1.5.0 whose remote policy is
  /// whatever [policy] returns at the time of each check.
  Future<InMemoryKeyValueStore> pumpGate(
    WidgetTester tester,
    GuardPolicy Function() policy,
  ) async {
    final store = InMemoryKeyValueStore();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appGuardProvider.overrideWith(
            (ref) async => AppGuard(
              currentVersion: AppVersion.parse('1.5.0'),
              load: () async => Ok(policy()),
              store: store,
            ),
          ),
        ],
        child: MaterialApp(theme: AppTheme.light(), home: const AppGate()),
      ),
    );
    await tester.pump(_splashWait);
    await tester.pump();
    return store;
  }

  testWidgets('maintenance blocks the app until a retry clears it', (
    tester,
  ) async {
    var maintenance = true;
    await pumpGate(
      tester,
      () => GuardPolicy(
        maintenance: maintenance,
        maintenanceMessage: 'Quay lại lúc 10:00',
      ),
    );

    expect(find.text('Đang bảo trì'), findsOneWidget);
    expect(find.text('Quay lại lúc 10:00'), findsOneWidget);
    expect(find.text('Email'), findsNothing);

    maintenance = false;
    await tester.tap(find.byKey(AppBlockedScreen.actionButtonKey));
    await tester.pumpAndSettle();

    expect(find.text('Đang bảo trì'), findsNothing);
    expect(find.text('Email'), findsOneWidget);
  });

  testWidgets('a version below the minimum forces an update', (tester) async {
    await pumpGate(
      tester,
      () => GuardPolicy(
        minimumVersion: AppVersion.parse('1.6.0'),
        storeUrl: Uri.parse('https://play.google.com/store/apps/details?id=x'),
      ),
    );

    expect(find.text('Cần cập nhật ứng dụng'), findsOneWidget);
    expect(find.text('Cập nhật ngay'), findsOneWidget);
    expect(find.text('Email'), findsNothing);
  });

  testWidgets('"Để sau" on an optional update snoozes it', (tester) async {
    final store = await pumpGate(
      tester,
      () => GuardPolicy(
        latestVersion: AppVersion.parse('1.7.0'),
        storeUrl: Uri.parse('https://play.google.com/store/apps/details?id=x'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Đã có phiên bản mới'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);

    await tester.tap(find.text('Để sau'));
    await tester.pumpAndSettle();

    expect(find.text('Đã có phiên bản mới'), findsNothing);
    expect(store.values.keys, contains(startsWith('app_guard')));
  });

  testWidgets('an up-to-date app opens normally', (tester) async {
    await pumpGate(
      tester,
      () => GuardPolicy(
        minimumVersion: AppVersion.parse('1.0.0'),
        latestVersion: AppVersion.parse('1.5.0'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppBlockedScreen), findsNothing);
    expect(find.text('Đã có phiên bản mới'), findsNothing);
    expect(find.text('Email'), findsOneWidget);
  });
}
