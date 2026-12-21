import 'dart:convert';
import 'dart:io';

import 'package:bakery_mobile/src/core/storage/preferences_key_value_store.dart';
import 'package:bakery_mobile/src/features/app_guard/data/datasources/app_config_api_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lehieu_app_guard/lehieu_app_guard.dart';
import 'package:lehieu_core/lehieu_core.dart' show FailureKind;
import 'package:shared_preferences/shared_preferences.dart';

AppConfigApiService _service(MockClientHandler handler) => AppConfigApiService(
  baseUrl: 'https://bakery.test',
  platform: 'android',
  client: MockClient(handler),
);

http.Response _json(Object body, [int status = 200]) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  status,
  headers: const {'content-type': 'application/json'},
);

void main() {
  group('AppConfigApiService.loadPolicy', () {
    test('reads the platform rules from /app-config.json', () async {
      late Uri requested;
      final result = await _service((request) async {
        requested = request.url;
        return _json({
          'maintenance': {'enabled': false},
          'platforms': {
            'android': {
              'minimum_version': '1.10.0',
              'latest_version': '1.14.0',
              'store_url': 'https://play.google.com/store/apps/details?id=x',
              'update_message': 'Bánh mới, giao nhanh hơn',
            },
            'ios': {'minimum_version': '9.0.0'},
          },
        });
      }).loadPolicy();

      expect(requested.toString(), 'https://bakery.test/app-config.json');
      final policy = result.valueOrNull!;
      expect(policy.minimumVersion, AppVersion.parse('1.10.0'));
      expect(policy.latestVersion, AppVersion.parse('1.14.0'));
      // Decoded as UTF-8 even though the header names no charset.
      expect(policy.updateMessage, 'Bánh mới, giao nhanh hơn');
    });

    test('404 means no config published: an empty policy', () async {
      final result = await _service(
        (_) async => http.Response('Not found', 404),
      ).loadPolicy();

      final policy = result.valueOrNull!;
      expect(policy.maintenance, isFalse);
      expect(policy.minimumVersion, isNull);
      expect(policy.latestVersion, isNull);
    });

    test('5xx is a server failure', () async {
      final result = await _service(
        (_) async => http.Response('bad gateway', 502),
      ).loadPolicy();

      expect(result.failureOrNull?.kind, FailureKind.server);
      expect(result.failureOrNull?.statusCode, 502);
    });

    test('a malformed document is an invalid response', () async {
      final result = await _service(
        (_) async => _json({
          'platforms': {
            'android': {'minimum_version': 'soon'},
          },
        }),
      ).loadPolicy();

      expect(result.failureOrNull?.kind, FailureKind.invalidResponse);
    });

    test('a transport error is reported as offline', () async {
      final result = await _service(
        (_) async => throw const SocketException('unreachable'),
      ).loadPolicy();

      expect(result.failureOrNull?.kind, FailureKind.offline);
    });
  });

  group('PreferencesKeyValueStore', () {
    test('writes, reads and deletes through shared_preferences', () async {
      SharedPreferences.setMockInitialValues({});
      final store = PreferencesKeyValueStore();

      expect(await store.read('k'), isNull);
      await store.write('k', 'v');
      expect(await store.read('k'), 'v');
      await store.delete('k');
      expect(await store.read('k'), isNull);
    });
  });
}
