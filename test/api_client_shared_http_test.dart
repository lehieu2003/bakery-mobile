import 'dart:convert';

import 'package:bakery_mobile/src/core/di/data_providers.dart';
import 'package:bakery_mobile/src/core/network/api_client.dart';
import 'package:bakery_mobile/src/core/storage/token_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Records every request it carries and whether anyone closed it.
class _RecordingClient extends http.BaseClient {
  _RecordingClient(this._server);

  final MockClient _server;
  final List<String> paths = [];
  int closes = 0;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    paths.add(request.url.path);
    return _server.send(request);
  }

  @override
  void close() => closes++;
}

http.Response _ok(Object data) =>
    http.Response(jsonEncode({'success': true, 'data': data}), 200);

void main() {
  test('every request goes through the one client it was given, which stays '
      'open', () async {
    final client = _RecordingClient(MockClient((_) async => _ok({})));
    final api = ApiClient(
      baseUrl: 'http://api.test',
      tokenProvider: () async => null,
      httpClient: client,
    );

    await api.get('/api/public/products');
    await api.post('/api/cart', body: const {});
    await api.delete('/api/cart/1');

    expect(client.paths, ['/api/public/products', '/api/cart', '/api/cart/1']);
    expect(client.closes, 0);
  });

  test(
    'the app API and the session refresh share httpClientProvider',
    () async {
      SharedPreferences.setMockInitialValues({});
      FlutterSecureStorage.setMockInitialValues({});
      // No expiry stored: the session is due, so the next request rotates it.
      await TokenStorage().saveToken('tok-old');

      final shared = _RecordingClient(
        MockClient((request) async {
          if (request.url.path == '/api/auth/refresh') {
            return _ok({
              'token': 'tok-new',
              'expiresAt': '2099-01-01T00:00:00.000Z',
            });
          }
          return _ok(const []);
        }),
      );
      final container = ProviderContainer(
        overrides: [httpClientProvider.overrideWithValue(shared)],
      );
      addTearDown(container.dispose);

      await container.read(apiClientProvider).get('/api/public/banners');

      expect(shared.paths, ['/api/auth/refresh', '/api/public/banners']);
      expect(shared.closes, 0);
    },
  );
}
