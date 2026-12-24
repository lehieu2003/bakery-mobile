import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bakery_mobile/src/core/l10n/app_locale.dart';
import 'package:bakery_mobile/src/core/config/app_config.dart';
import 'package:bakery_mobile/src/core/crash/crash_reporting.dart';
import 'package:bakery_mobile/src/core/di/data_providers.dart';
import 'package:bakery_mobile/src/core/di/app_providers.dart';
import 'package:bakery_mobile/src/core/push/push_messaging.dart';
import 'package:bakery_mobile/src/core/network/connectivity.dart';
import 'package:bakery_mobile/src/core/theme/app_theme.dart';
import 'package:bakery_mobile/src/features/app_guard/presentation/soft_update_offer.dart';
import 'package:bakery_mobile/src/features/notifications/presentation/widgets/push_notifications_host.dart';
import 'package:bakery_mobile/src/shared/widgets/offline_banner_widget.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const config = AppConfig();
  // `.env` is a per-machine dev override; production reads only the values
  // compiled in from config/prod.json.
  if (!config.isProd) {
    try {
      await dotenv.load(fileName: '.env');
    } catch (_) {}
  }
  if (config.baseUrl.isEmpty) {
    throw StateError(
      'API_BASE_URL is empty — build with '
      '--dart-define-from-file=config/${config.flavor.name}.json',
    );
  }
  final pushMessaging = await initPushMessaging();
  // After push: Firebase is started there.
  await initCrashReporting(enabled: config.isProd);
  runApp(
    ProviderScope(
      overrides: [pushMessagingProvider.overrideWithValue(pushMessaging)],
      child: const BakeryMobileApp(),
    ),
  );
}

class BakeryMobileApp extends ConsumerStatefulWidget {
  const BakeryMobileApp({super.key});

  @override
  ConsumerState<BakeryMobileApp> createState() => _BakeryMobileAppState();
}

class _BakeryMobileAppState extends ConsumerState<BakeryMobileApp> {
  @override
  void initState() {
    super.initState();
    // The router shows the splash until startup is done, then offers an
    // optional update over the first screen. Started after the first frame:
    // startup updates providers the router is reading while it builds.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final container = ProviderScope.containerOf(context, listen: false);
      await ref.read(appStartupProvider.notifier).start();
      if (mounted) await offerSoftUpdate(container);
    });
  }

  @override
  Widget build(BuildContext context) {
    const config = AppConfig();
    return MaterialApp.router(
      title: 'Phương Loan Bakery',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      locale: appLocale,
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      routerConfig: ref.watch(appRouterProvider),
      builder: (context, child) {
        Widget app = PushNotificationsHost(
          child: ConnectivityWatcher(
            child: OfflineBannerWidget(child: child ?? const SizedBox.shrink()),
          ),
        );
        // Non-production builds carry a corner ribbon so they are never
        // mistaken for the store app.
        if (!config.isProd) {
          app = Banner(
            message: config.flavor.name.toUpperCase(),
            location: BannerLocation.topEnd,
            child: app,
          );
        }
        return app;
      },
    );
  }
}
