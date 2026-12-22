import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Where crashes the app did not catch are sent.
abstract interface class CrashReporter {
  /// An error the Flutter framework caught (build, layout, paint…).
  Future<void> recordFlutterFatal(FlutterErrorDetails details);

  /// An error nothing caught, such as a failed Future no one awaited.
  Future<void> recordError(
    Object error,
    StackTrace stack, {
    required bool fatal,
  });
}

/// Used in dev builds and when Firebase is not configured: sends nothing.
class DisabledCrashReporter implements CrashReporter {
  const DisabledCrashReporter();

  @override
  Future<void> recordFlutterFatal(FlutterErrorDetails details) async {}

  @override
  Future<void> recordError(
    Object error,
    StackTrace stack, {
    required bool fatal,
  }) async {}
}

class FirebaseCrashReporter implements CrashReporter {
  const FirebaseCrashReporter(this._crashlytics);

  final FirebaseCrashlytics _crashlytics;

  @override
  Future<void> recordFlutterFatal(FlutterErrorDetails details) =>
      _crashlytics.recordFlutterFatalError(details);

  @override
  Future<void> recordError(
    Object error,
    StackTrace stack, {
    required bool fatal,
  }) => _crashlytics.recordError(error, stack, fatal: fatal);
}

/// Sends every uncaught error to [reporter]. The handler that was there
/// before (Flutter's console output) still runs for framework errors.
void installCrashHandlers(CrashReporter reporter) {
  final previous = FlutterError.onError;
  FlutterError.onError = (details) {
    previous?.call(details);
    reporter.recordFlutterFatal(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    reporter.recordError(error, stack, fatal: true);
    return true;
  };
}

/// Starts crash reporting once Firebase is up (see `initPushMessaging`).
///
/// Only [enabled] builds (prod) send reports: dev builds turn collection off,
/// so crashes from development never mix with what customers hit. Without
/// Firebase (no config in this build) the app runs on without reports.
Future<CrashReporter> initCrashReporting({required bool enabled}) async {
  if (Firebase.apps.isEmpty) return const DisabledCrashReporter();
  try {
    final crashlytics = FirebaseCrashlytics.instance;
    // Stored by the SDK: also covers native crashes on the next launches.
    await crashlytics.setCrashlyticsCollectionEnabled(enabled);
    if (!enabled) return const DisabledCrashReporter();
    final reporter = FirebaseCrashReporter(crashlytics);
    installCrashHandlers(reporter);
    return reporter;
  } catch (error) {
    debugPrint('Crash reporting off: $error');
    return const DisabledCrashReporter();
  }
}
