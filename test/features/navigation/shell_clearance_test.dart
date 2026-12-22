import 'package:bakery_mobile/src/core/theme/app_spacing.dart';
import 'package:bakery_mobile/src/features/navigation/presentation/shell_clearance.dart';
import 'package:bakery_mobile/src/features/profile/presentation/screens/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_api_client.dart';
import '../../helpers/pump_app.dart';

/// What MainLayout's `extendBody` hands its tabs: the bottom bar's height
/// plus the system navigation inset.
const double _barInset = 88;

Widget _underShellBar(Widget child) => MediaQuery(
  data: const MediaQueryData(padding: EdgeInsets.only(bottom: _barInset)),
  child: child,
);

void main() {
  testWidgets('clearance covers the bar, the raised cart button and a gap', (
    tester,
  ) async {
    late double clearance;
    await tester.pumpWidget(
      _underShellBar(
        Builder(
          builder: (context) {
            clearance = shellBottomClearance(context);
            return const SizedBox();
          },
        ),
      ),
    );

    expect(clearance, _barInset + shellFabOverhang + AppSpacing.lg);
  });

  testWidgets('the profile list ends above the bottom bar', (tester) async {
    final api = FakeApiClient()
      ..stub('GET', '/api/membership/benefits', (_) => <String, dynamic>{})
      ..stub('GET', '/api/orders', (_) => {'orders': <Object>[]})
      ..stub('GET', '/api/notifications', (_) => {'notifications': <Object>[]});

    await pumpApp(tester, _underShellBar(const ProfileScreen()), api: api);
    await tester.pump();

    final list = tester.widget<ListView>(find.byType(ListView).first);
    final padding = list.padding!.resolve(TextDirection.ltr);
    expect(padding.bottom, _barInset + shellFabOverhang + AppSpacing.lg);
  });
}
