import 'package:bakery_mobile/src/core/di/app_providers.dart';
import 'package:bakery_mobile/src/core/di/data_providers.dart';
import 'package:bakery_mobile/src/core/network/api_client.dart';
import 'package:bakery_mobile/src/core/network/api_exception.dart';
import 'package:bakery_mobile/src/core/storage/token_storage.dart';
import 'package:bakery_mobile/src/features/auth/data/datasources/auth_api_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_api_client.dart';
import '../../helpers/fixture.dart';

const _mePath = '/api/auth/me';

const _adminJson = {
  'id': 'admin-1',
  'email': 'owner@bakery.vn',
  'name': 'Chủ tiệm',
  'role': 'ADMIN',
};

/// One app launch: a fresh container (as after a restart) over the same
/// mocked secure store / SharedPreferences, so only persisted state carries
/// over between launches.
Future<ProviderContainer> _launch(FakeApiClient api) async {
  final container = ProviderContainer(
    overrides: [authApiServiceProvider.overrideWithValue(AuthApiService(api))],
  );
  addTearDown(container.dispose);
  await container.read(authViewModelProvider.notifier).bootstrap();
  return container;
}

Future<String?> _storedToken() => TokenStorage().readToken();

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await TokenStorage().saveToken('session-token');
  });

  /// A launch while online, so the app has seen the signed-in user once.
  Future<void> launchOnline() async {
    final api = FakeApiClient()
      ..stub('GET', _mePath, (_) => {'user': _adminJson});
    final container = await _launch(api);
    expect(container.read(authViewModelProvider).user?.role, 'ADMIN');
  }

  group('bootstrap when /me gets no answer', () {
    test('offline: stays signed in as the last known user', () async {
      await launchOnline();

      final offline = FakeApiClient()
        ..stub(
          'GET',
          _mePath,
          (_) => throw ApiException(
            networkErrorMessage,
            kind: ApiErrorKind.network,
          ),
        );
      final container = await _launch(offline);

      final state = container.read(authViewModelProvider);
      expect(state.isAuthenticated, isTrue);
      expect(state.user?.id, 'admin-1');
      expect(state.user?.role, 'ADMIN');
      expect(await _storedToken(), 'session-token');
    });

    test('timeout: keeps the session', () async {
      await launchOnline();

      final slow = FakeApiClient()
        ..stub(
          'GET',
          _mePath,
          (_) => throw ApiException(
            timeoutErrorMessage,
            kind: ApiErrorKind.timeout,
          ),
        );
      final container = await _launch(slow);

      expect(container.read(authViewModelProvider).isAuthenticated, isTrue);
      expect(await _storedToken(), 'session-token');
    });

    test('server error (5xx): keeps the session', () async {
      await launchOnline();

      final down = FakeApiClient()..stubError('GET', _mePath, statusCode: 502);
      final container = await _launch(down);

      expect(container.read(authViewModelProvider).isAuthenticated, isTrue);
      expect(await _storedToken(), 'session-token');
    });

    test(
      'no user remembered yet: shown signed out, but the token survives',
      () async {
        final offline = FakeApiClient()
          ..stub(
            'GET',
            _mePath,
            (_) => throw ApiException(
              networkErrorMessage,
              kind: ApiErrorKind.network,
            ),
          );
        final container = await _launch(offline);

        expect(container.read(authViewModelProvider).isAuthenticated, isFalse);
        expect(await _storedToken(), 'session-token');
      },
    );
  });

  test('401 from /me: signs out and forgets token and user', () async {
    await launchOnline();

    final refused = FakeApiClient()
      ..stubError('GET', _mePath, fixtureName: error401, statusCode: 401);
    final container = await _launch(refused);
    expect(container.read(authViewModelProvider).isAuthenticated, isFalse);
    expect(await _storedToken(), isNull);

    // Even offline afterwards, the dropped session does not come back.
    final offline = FakeApiClient()
      ..stub(
        'GET',
        _mePath,
        (_) =>
            throw ApiException(networkErrorMessage, kind: ApiErrorKind.network),
      );
    final next = await _launch(offline);
    expect(next.read(authViewModelProvider).isAuthenticated, isFalse);
  });

  test('logout forgets the remembered user', () async {
    await launchOnline();
    final api = FakeApiClient()
      ..stub('GET', _mePath, (_) => {'user': _adminJson})
      ..stub('POST', '/api/auth/logout', (_) => null);
    final container = await _launch(api);
    await container.read(authViewModelProvider.notifier).logout();

    // Signed in again elsewhere with a new token, then launched offline:
    // the previous account's profile must not be shown.
    await TokenStorage().saveToken('other-token');
    final offline = FakeApiClient()
      ..stub(
        'GET',
        _mePath,
        (_) =>
            throw ApiException(networkErrorMessage, kind: ApiErrorKind.network),
      );
    final next = await _launch(offline);
    expect(next.read(authViewModelProvider).isAuthenticated, isFalse);
  });
}
