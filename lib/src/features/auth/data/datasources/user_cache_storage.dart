import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:bakery_mobile/src/features/auth/data/dtos/user_dto.dart';

/// The signed-in user as last confirmed by the server, so a launch without
/// a server answer (offline, timeout, 5xx) opens the app as that user
/// instead of the login screen.
///
/// Kept in the secure store next to the token: it holds email and phone.
/// It is only read while a token exists, and is replaced on every sign-in.
class UserCacheStorage {
  UserCacheStorage({FlutterSecureStorage? secureStorage})
    : _secure = secureStorage ?? const FlutterSecureStorage();

  static const _key = 'bakery_last_user';

  final FlutterSecureStorage _secure;

  Future<UserDto?> read() async {
    try {
      final raw = await _secure.read(key: _key);
      if (raw == null) return null;
      final json = jsonDecode(raw);
      return json is Map<String, dynamic> ? UserDto.fromJson(json) : null;
    } catch (error) {
      debugPrint('UserCacheStorage: read failed: $error');
      return null;
    }
  }

  Future<void> save(UserDto user) async {
    try {
      await _secure.write(key: _key, value: jsonEncode(user.toJson()));
    } catch (error) {
      debugPrint('UserCacheStorage: write failed: $error');
    }
  }

  Future<void> clear() async {
    try {
      await _secure.delete(key: _key);
    } catch (error) {
      debugPrint('UserCacheStorage: delete failed: $error');
    }
  }
}
