import 'dart:ui';

import 'package:bakery_mobile/src/core/crash/crash_reporting.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

/// Keeps what the app would have sent to Crashlytics.
class _RecordingReporter implements CrashReporter {
  final List<FlutterErrorDetails> flutterErrors = [];
  final List<(Object, StackTrace, bool)> errors = [];

  @override
  Future<void> recordFlutterFatal(FlutterErrorDetails details) async =>
      flutterErrors.add(details);

  @override
  Future<void> recordError(
    Object error,
    StackTrace stack, {
    required bool fatal,
  }) async => errors.add((error, stack, fatal));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FlutterExceptionHandler? originalFlutterHandler;
  late ErrorCallback? originalPlatformHandler;

  setUp(() {
    originalFlutterHandler = FlutterError.onError;
    originalPlatformHandler = PlatformDispatcher.instance.onError;
  });

  tearDown(() {
    FlutterError.onError = originalFlutterHandler;
    PlatformDispatcher.instance.onError = originalPlatformHandler;
  });

  test('a framework error is reported and still reaches the previous '
      'handler', () {
    final seenBefore = <FlutterErrorDetails>[];
    FlutterError.onError = seenBefore.add;
    final reporter = _RecordingReporter();

    installCrashHandlers(reporter);
    final details = FlutterErrorDetails(exception: StateError('build failed'));
    FlutterError.onError!(details);

    expect(reporter.flutterErrors, [details]);
    expect(seenBefore, [details]);
  });

  test('an uncaught async error is reported as fatal and marked handled', () {
    final reporter = _RecordingReporter();

    installCrashHandlers(reporter);
    final error = StateError('lost future');
    final stack = StackTrace.current;
    final handled = PlatformDispatcher.instance.onError!(error, stack);

    expect(handled, isTrue);
    expect(reporter.errors, [(error, stack, true)]);
  });

  test('the disabled reporter accepts errors and sends nothing', () async {
    const reporter = DisabledCrashReporter();

    await reporter.recordError(StateError('x'), StackTrace.empty, fatal: true);
    await reporter.recordFlutterFatal(
      FlutterErrorDetails(exception: StateError('y')),
    );
  });
}
