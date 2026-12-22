import 'package:bakery_mobile/src/features/catalog/presentation/catalog_keys.dart';
import 'package:bakery_mobile/src/features/navigation/presentation/screens/app_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_api_client.dart';
import '../../helpers/pump_app.dart';
import '../catalog/catalog_fixtures.dart';

void main() {
  testWidgets('tapping the open home tab again scrolls home to the top', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(400, 700)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final api = FakeApiClient();
    stubHome(api);
    api
      ..stub('GET', bannersPath, (_) => <Object>[])
      ..stub('GET', categoriesPath, (_) => {'categories': <Object>[]});
    await pumpApp(tester, const MainLayout(), api: api);
    await tester.pumpAndSettle();

    final list = find.byKey(HomeKeys.list);
    await tester.drag(list, const Offset(0, -300));
    await tester.pumpAndSettle();
    final position = tester
        .state<ScrollableState>(
          find.descendant(of: list, matching: find.byType(Scrollable)).first,
        )
        .position;
    expect(position.pixels, greaterThan(0));

    await tester.tap(find.byIcon(Icons.home));
    await tester.pumpAndSettle();

    expect(position.pixels, 0);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
