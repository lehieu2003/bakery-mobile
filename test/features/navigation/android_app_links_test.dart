import 'dart:io';

import 'package:bakery_mobile/src/features/pages/presentation/widgets/page_templates.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every built-in page is claimed as an Android App Link', () {
    // The router opens these bakery-web paths on the page screen; Android
    // only hands the app the ones its intent filter lists.
    final manifest = File(
      'android/app/src/main/AndroidManifest.xml',
    ).readAsStringSync();
    for (final slug in builtInPageSlugs) {
      expect(
        manifest,
        contains('android:path="/$slug"'),
        reason: 'AndroidManifest.xml does not claim /$slug',
      );
    }
  });
}
