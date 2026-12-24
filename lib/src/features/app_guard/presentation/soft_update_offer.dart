import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lehieu_app_guard/lehieu_app_guard.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:bakery_mobile/src/core/di/app_providers.dart';
import 'package:bakery_mobile/src/core/navigation/app_navigator.dart';
import 'package:bakery_mobile/src/features/app_guard/presentation/widgets/soft_update_dialog.dart';

/// Opens the store page of an update.
Future<void> openStore(Uri url) async {
  await launchUrl(url, mode: LaunchMode.externalApplication);
}

/// Offers the optional update the guard found, over whatever screen is open.
/// Does nothing when there is none. Takes the [container] rather than a
/// widget's ref: the screen that asked may be gone by the time it answers.
Future<void> offerSoftUpdate(ProviderContainer container) async {
  // Let the router leave the splash first: a dialog opened over a page the
  // router then replaces would close with that page.
  await WidgetsBinding.instance.endOfFrame;
  final status = container.read(appGuardViewModelProvider).status;
  final context = appNavigatorKey.currentContext;
  if (status is! GuardSoftUpdate || context == null || !context.mounted) {
    return;
  }
  final choice = await showDialog<SoftUpdateChoice>(
    context: context,
    builder: (_) => SoftUpdateDialog(update: status),
  );
  final guard = container.read(appGuardViewModelProvider.notifier);
  switch (choice) {
    case SoftUpdateChoice.later:
      await guard.snoozeUpdate();
    case SoftUpdateChoice.update:
      guard.dismissUpdate();
      final storeUrl = status.storeUrl;
      if (storeUrl != null) await openStore(storeUrl);
    case null:
      guard.dismissUpdate();
  }
}
