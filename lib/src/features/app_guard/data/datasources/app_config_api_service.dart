import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:lehieu_app_guard/lehieu_app_guard.dart';
import 'package:lehieu_core/lehieu_core.dart' show FailureKind;

/// Static remote config published next to bakery-web (its `public/` folder).
const String appConfigPath = '/app-config.json';

/// Short on purpose: the check runs behind the splash screen.
const Duration appConfigTimeout = Duration(seconds: 5);

/// Fetches the startup policy (maintenance, minimum/latest version).
///
/// It does not go through `ApiClient`: the document is public, needs no
/// session or device headers, and must not trigger a token refresh.
class AppConfigApiService {
  AppConfigApiService({
    required this.baseUrl,
    required this.platform,
    http.Client? client,
    this.timeout = appConfigTimeout,
  }) : _client = client;

  final String baseUrl;

  /// `android` or `ios`: the key read under `platforms` in the document.
  final String platform;
  final Duration timeout;
  final http.Client? _client;

  /// A 404 means no config is published yet: an empty policy, so the app
  /// opens normally and any cached policy is replaced. Other failures are
  /// returned as [Err]; the guard then falls back to its cached policy.
  Future<Result<GuardPolicy>> loadPolicy() async {
    final client = _client ?? http.Client();
    final http.Response response;
    try {
      response = await client
          .get(
            Uri.parse('$baseUrl$appConfigPath'),
            headers: const {'Accept': 'application/json'},
          )
          .timeout(timeout);
    } on TimeoutException {
      return const Err(ApiFailure(kind: FailureKind.timeout));
    } catch (error) {
      if (error is Error) rethrow;
      return const Err(ApiFailure(kind: FailureKind.offline));
    } finally {
      if (_client == null) client.close();
    }

    final status = response.statusCode;
    if (status == 404) return const Ok(GuardPolicy());
    if (status != 200) {
      return Err(
        ApiFailure(
          kind: status >= 500 ? FailureKind.server : FailureKind.http,
          statusCode: status,
        ),
      );
    }
    try {
      final body = jsonDecode(utf8.decode(response.bodyBytes));
      return Ok(GuardPolicy.fromJson(body, platform: platform));
    } on FormatException catch (error) {
      return Err(
        ApiFailure(
          kind: FailureKind.invalidResponse,
          statusCode: status,
          message: error.message,
        ),
      );
    }
  }
}
