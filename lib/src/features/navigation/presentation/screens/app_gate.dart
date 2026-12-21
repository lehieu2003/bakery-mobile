import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lehieu_app_guard/lehieu_app_guard.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:bakery_mobile/src/core/di/app_providers.dart';
import 'package:bakery_mobile/src/features/admin/shell/presentation/screens/admin_shell.dart';
import 'package:bakery_mobile/src/features/app_guard/presentation/screens/app_blocked_screen.dart';
import 'package:bakery_mobile/src/features/app_guard/presentation/widgets/soft_update_dialog.dart';
import 'package:bakery_mobile/src/features/navigation/presentation/screens/app_shell.dart';
import 'package:bakery_mobile/src/features/navigation/presentation/screens/auth_layout.dart';
import 'package:bakery_mobile/src/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:bakery_mobile/src/features/onboarding/presentation/screens/splash_screen.dart';

class AppGate extends ConsumerStatefulWidget {
  const AppGate({super.key});

  @override
  ConsumerState<AppGate> createState() => _AppGateState();
}

class _AppGateState extends ConsumerState<AppGate> {
  bool _gateReady = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _bootstrap();
    });
  }

  /// The splash stays up at least this long, even when bootstrap is
  /// instant, so it reads as an intentional screen rather than a flicker.
  static const Duration _minSplashDuration = Duration(milliseconds: 1200);

  Future<void> _bootstrap() async {
    await Future.wait([
      ref.read(authViewModelProvider.notifier).bootstrap(),
      ref.read(onboardingViewModelProvider.notifier).bootstrap(),
      ref.read(appGuardViewModelProvider.notifier).bootstrap(),
      Future<void>.delayed(_minSplashDuration),
    ]);
    if (!mounted) return;
    setState(() => _gateReady = true);
    await _offerUpdate();
  }

  /// Maintenance "Thử lại": reads the policy again.
  Future<void> _recheckGuard() async {
    await ref.read(appGuardViewModelProvider.notifier).bootstrap();
    await _offerUpdate();
  }

  Future<void> _offerUpdate() async {
    final status = ref.read(appGuardViewModelProvider).status;
    if (!mounted || status is! GuardSoftUpdate) return;
    final choice = await showDialog<SoftUpdateChoice>(
      context: context,
      builder: (_) => SoftUpdateDialog(update: status),
    );
    final guard = ref.read(appGuardViewModelProvider.notifier);
    switch (choice) {
      case SoftUpdateChoice.later:
        await guard.snoozeUpdate();
      case SoftUpdateChoice.update:
        guard.dismissUpdate();
        final storeUrl = status.storeUrl;
        if (storeUrl != null) await _openStore(storeUrl);
      case null:
        guard.dismissUpdate();
    }
  }

  Future<void> _openStore(Uri url) async {
    await launchUrl(url, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authViewModelProvider);
    final onboardingState = ref.watch(onboardingViewModelProvider);
    final guardState = ref.watch(appGuardViewModelProvider);

    if (!_gateReady ||
        authState.isBootstrapping ||
        onboardingState.isBootstrapping ||
        guardState.isChecking) {
      return const SplashScreen();
    }

    // Maintenance and forced updates block everyone, admins included: the
    // policy is a file on bakery-web, so nobody is locked out of changing it.
    if (guardState.status.blocksApp) {
      return AppBlockedScreen(
        status: guardState.status,
        onRetry: _recheckGuard,
        onUpdate: _openStore,
      );
    }

    // ADMIN goes straight to the admin shell — onboarding is customer-facing.
    final user = authState.user;
    if (authState.isAuthenticated && user?.role == 'ADMIN') {
      return const AdminShell();
    }

    if (!onboardingState.hasSeenOnboarding) {
      return OnboardingScreen(
        onComplete: ref.read(onboardingViewModelProvider.notifier).complete,
      );
    }

    if (authState.isAuthenticated) {
      return const MainLayout();
    }

    return const AuthLayout();
  }
}
