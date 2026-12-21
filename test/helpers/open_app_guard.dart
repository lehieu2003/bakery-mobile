import 'package:bakery_mobile/src/core/di/data_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lehieu_app_guard/lehieu_app_guard.dart';

/// Replaces the startup guard with one that has no rules, so AppGate tests
/// neither read package info nor fetch `/app-config.json`.
Override openAppGuardOverride() => appGuardProvider.overrideWith(
  (ref) async => AppGuard(
    currentVersion: AppVersion.parse('1.0.0'),
    load: () async => const Ok(GuardPolicy()),
  ),
);
