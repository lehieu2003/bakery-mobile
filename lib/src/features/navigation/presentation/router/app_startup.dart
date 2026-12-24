import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bakery_mobile/src/core/di/app_providers.dart';

/// Reads the session, onboarding and the app guard once at launch. The
/// state turns `true` when all three are done and the splash has shown at
/// least [minSplashDuration]; the router keeps the splash up until then.
class AppStartupController extends Notifier<bool> {
  /// The splash stays up at least this long, even when startup is instant,
  /// so it reads as an intentional screen rather than a flicker.
  static const Duration minSplashDuration = Duration(milliseconds: 1200);

  Future<void>? _running;

  @override
  bool build() => false;

  /// Starts once; later calls wait for the same run.
  Future<void> start() => _running ??= _run();

  Future<void> _run() async {
    await Future.wait([
      ref.read(authViewModelProvider.notifier).bootstrap(),
      ref.read(onboardingViewModelProvider.notifier).bootstrap(),
      ref.read(appGuardViewModelProvider.notifier).bootstrap(),
      Future<void>.delayed(minSplashDuration),
    ]);
    state = true;
  }
}
