import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lehieu_app_guard/lehieu_app_guard.dart';

import 'package:bakery_mobile/src/core/di/data_providers.dart';

class AppGuardState {
  const AppGuardState({
    this.isChecking = false,
    this.status = const GuardReady(),
  });

  final bool isChecking;
  final GuardState status;
}

/// Startup gate: maintenance, forced update or an optional update.
///
/// Fails open — a guard that cannot run (no package info, a bug) lets the
/// app start; only a policy that was actually read can block it.
class AppGuardViewModel extends Notifier<AppGuardState> {
  @override
  AppGuardState build() => const AppGuardState();

  Future<void> bootstrap() async {
    state = AppGuardState(isChecking: true, status: state.status);
    GuardState status;
    try {
      final guard = await ref.read(appGuardProvider.future);
      status = await guard.check();
    } catch (error) {
      if (kDebugMode) debugPrint('[AppGuard] check skipped: $error');
      status = const GuardReady();
    }
    state = AppGuardState(status: status);
  }

  /// "Để sau" on the optional update: hidden until the snooze ends.
  Future<void> snoozeUpdate() async {
    final update = state.status;
    if (update is! GuardSoftUpdate) return;
    state = const AppGuardState();
    try {
      final guard = await ref.read(appGuardProvider.future);
      await guard.snooze(update);
    } catch (error) {
      if (kDebugMode) debugPrint('[AppGuard] snooze not saved: $error');
    }
  }

  /// The optional update was shown and closed without snoozing: it is
  /// offered again on the next launch.
  void dismissUpdate() {
    if (state.status is GuardSoftUpdate) state = const AppGuardState();
  }
}
