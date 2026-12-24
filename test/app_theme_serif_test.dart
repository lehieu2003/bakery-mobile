import 'dart:io';

import 'package:bakery_mobile/src/core/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';

// Headings use the web's serif (Playfair Display, --font-serif); body text,
// buttons and prices keep the default sans.
void main() {
  final theme = AppTheme.light();

  test('display and headline styles use the serif family', () {
    final text = theme.textTheme;
    final styles = {
      'displayLarge': text.displayLarge,
      'displayMedium': text.displayMedium,
      'displaySmall': text.displaySmall,
      'headlineLarge': text.headlineLarge,
      'headlineMedium': text.headlineMedium,
      'headlineSmall': text.headlineSmall,
    };
    for (final entry in styles.entries) {
      expect(
        entry.value?.fontFamily,
        AppTheme.fontSerif,
        reason: '${entry.key} should be serif',
      );
    }
  });

  test('app bar titles use the serif family', () {
    expect(theme.appBarTheme.titleTextStyle?.fontFamily, AppTheme.fontSerif);
  });

  test('title, body and label styles stay sans (prices, buttons, body)', () {
    final text = theme.textTheme;
    for (final style in [
      text.titleLarge,
      text.titleMedium,
      text.titleSmall,
      text.bodyLarge,
      text.bodyMedium,
      text.bodySmall,
      text.labelLarge,
    ]) {
      expect(style?.fontFamily, isNot(AppTheme.fontSerif));
    }
  });

  test('pubspec bundles the serif family at weights 600 and 700', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('- family: ${AppTheme.fontSerif}'));

    final assets = RegExp(
      r'- asset: (assets/fonts/PlayfairDisplay-\w+\.ttf)\s+weight: (\d+)',
    ).allMatches(pubspec).map((m) => (path: m[1]!, weight: m[2]!)).toList();

    expect(assets.map((a) => a.weight), containsAll(['600', '700']));
    for (final asset in assets) {
      expect(
        File(asset.path).existsSync(),
        isTrue,
        reason: '${asset.path} is missing',
      );
    }
  });
}
